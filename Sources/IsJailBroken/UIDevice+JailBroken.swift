//
//  UIDevice+JailBroken.swift
//  IsJailBroken
//
//  Created by Vineet Choudhary on 07/02/20.
//  Copyright © 2020 Developer Insider. All rights reserved.
//

#if os(iOS)
import MachO
import UIKit

extension UIDevice {
    /// `true` in the iOS Simulator.
    public var isSimulator: Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }

    /// `true` if at least one sign of a jailbreak was found.
    ///
    /// Always `false` in the simulator and on a Mac.
    public var isJailBroken: Bool {
        return !jailBreakSigns.isEmpty
    }

    /// Everything that was found. Empty on a normal iPhone or iPad.
    public var jailBreakSigns: [JailBreakSign] {
        // Here an app sees the files of macOS. Some of them, like /bin/bash, exist on an iPhone only after a jailbreak.
        if isSimulator || ProcessInfo.processInfo.isMacCatalystApp { return [] }
        return JailBreakCheck.signs()
    }
}

/// One thing that does not exist on a normal iPhone or iPad.
public struct JailBreakSign: Hashable, Sendable {
    public enum Kind: String, CaseIterable, Sendable {
        /// A file, folder or link of a jailbreak.
        case file
        /// A library of a jailbreak, loaded into this app.
        case library
        /// A volume that a jailbreak put in the place of a system folder.
        case mount
        /// A folder outside of this app in which the app can write.
        case write
    }

    public let kind: Kind
    /// Where it was found, for example `/var/jb`.
    public let path: String

    /// For previews and tests of your own app.
    public init(kind: Kind, path: String) {
        self.kind = kind
        self.path = path
    }
}

/// The checks. They leave out `stat`, `lstat` and `statfs`, because Apple allows these calls only for
/// reasons that do not fit here. So an app does not need an entry in its privacy manifest.
enum JailBreakCheck {
    static func signs() -> [JailBreakSign] {
        return files.filter(exists).map { JailBreakSign(kind: .file, path: $0) }
            + loadedLibraries().filter(isFromJailBreak).map { JailBreakSign(kind: .library, path: $0) }
            + mountPoints().filter(mounts.contains).map { JailBreakSign(kind: .mount, path: $0) }
            + ["/private"].filter(canWrite).map { JailBreakSign(kind: .write, path: $0) }
    }

    // MARK: What to look for

    static let files = [
        "/var/jb",                       // Dopamine, palera1n and others since iOS 15: a link to all their files
        "/usr/lib/systemhook.dylib",     // Dopamine
        "/cores/binpack",                // palera1n
        "/var/binpack",                  // checkra1n
        "/Applications/Cydia.app",
        "/Applications/Sileo.app",
        "/Applications/Zebra.app",
        "/etc/apt",                      // used by Cydia, Sileo and Zebra
        "/Library/MobileSubstrate",      // changes to other apps ("tweaks")
        "/usr/lib/TweakInject",
        "/bin/bash",
        "/usr/sbin/sshd",
        "/usr/libexec/sftp-server"
    ]

    /// Parts of the paths of libraries that jailbreaks load into apps.
    static let libraries = [
        "/var/jb/", "/procursus/",       // Dopamine, palera1n
        "/systemhook.dylib",             // Dopamine, palera1n
        "/.jbroot-",                     // RootHide
        "/MobileSubstrate/", "/CydiaSubstrate.framework/", "/libsubstrate.dylib",
        "/TweakInject", "/TweakLoader.dylib", "/libellekit.dylib", "/libhooker.dylib", "/libsubstitute."
    ]

    static let mounts = [
        "/usr/lib",                      // Dopamine
        "/cores", "/cores/binpack"       // palera1n
    ]

    // MARK: How to look for it

    /// `fileExists` follows a link and says "no" if the target is missing or closed to this app.
    /// So this also asks for the link itself.
    static func exists(_ path: String) -> Bool {
        return FileManager.default.fileExists(atPath: path)
            || (try? FileManager.default.destinationOfSymbolicLink(atPath: path)) != nil
    }

    /// `strstr` instead of `contains`, because an app has more than 600 libraries: 2 ms instead of 50.
    static func isFromJailBreak(_ library: String) -> Bool {
        return libraries.contains { strstr(library, $0) != nil }
    }

    static func loadedLibraries() -> [String] {
        return (0..<_dyld_image_count()).compactMap { index in
            _dyld_get_image_name(index).map { String(cString: $0) }
        }
    }

    static func mountPoints() -> [String] {
        let count = Int(getfsstat(nil, 0, MNT_NOWAIT))
        guard count > 0 else { return [] }
        var volumes = Array(repeating: statfs(), count: count)
        let found = Int(getfsstat(&volumes, Int32(count * MemoryLayout<statfs>.stride), MNT_NOWAIT))
        return volumes.prefix(max(found, 0)).map { volume in
            withUnsafeBytes(of: volume.f_mntonname) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
        }
    }

    /// Creates an empty file in the folder and removes it again.
    static func canWrite(_ folder: String) -> Bool {
        let file = folder + "/" + UUID().uuidString
        guard FileManager.default.createFile(atPath: file, contents: nil) else { return false }
        try? FileManager.default.removeItem(atPath: file)
        return true
    }
}
#endif
