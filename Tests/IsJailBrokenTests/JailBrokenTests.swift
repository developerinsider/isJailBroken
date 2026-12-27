#if os(iOS)
import XCTest
@testable import IsJailBroken

final class JailBrokenTests: XCTestCase {
    private var folder = URL(fileURLWithPath: "/")
    private let files = FileManager.default

    override func setUpWithError() throws {
        folder = files.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try files.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try files.removeItem(at: folder)
    }

    // MARK: The answer in the simulator and on a Mac

    @MainActor
    func testSimulatorAndMacAreNotJailBroken() {
        XCTAssertTrue(JailBreakCheck.exists("/bin/bash"), "this computer has the file, so the test means something")
        XCTAssertFalse(UIDevice.current.isJailBroken)
        XCTAssertEqual(UIDevice.current.jailBreakSigns, [])
    }

    @MainActor
    func testIsSimulator() {
        XCTAssertEqual(UIDevice.current.isSimulator, !ProcessInfo.processInfo.isMacCatalystApp)
    }

    // MARK: Files

    func testFindsFilesFoldersAndLinks() throws {
        let file = folder.appendingPathComponent("file").path
        let link = folder.appendingPathComponent("link").path
        let brokenLink = folder.appendingPathComponent("broken").path
        XCTAssertTrue(files.createFile(atPath: file, contents: nil))
        try files.createSymbolicLink(atPath: link, withDestinationPath: file)
        try files.createSymbolicLink(atPath: brokenLink, withDestinationPath: folder.path + "/missing")

        XCTAssertTrue(JailBreakCheck.exists(folder.path))
        XCTAssertTrue(JailBreakCheck.exists(file))
        XCTAssertTrue(JailBreakCheck.exists(link))
        XCTAssertFalse(files.fileExists(atPath: brokenLink), "fileExists alone misses this link")
        XCTAssertTrue(JailBreakCheck.exists(brokenLink))
        XCTAssertFalse(JailBreakCheck.exists(folder.path + "/missing"))
    }

    /// The simulator contains a copy of the system files of iOS. None of them may be on the list.
    func testNoFileOfIOSIsOnTheList() throws {
        guard let system = ProcessInfo.processInfo.environment["SIMULATOR_ROOT"] else { throw XCTSkip("only in the simulator") }
        XCTAssertTrue(JailBreakCheck.exists(system + "/usr/lib"))
        XCTAssertEqual(JailBreakCheck.files.filter { JailBreakCheck.exists(system + $0) }, [])
    }

    // MARK: Libraries

    func testFindsLibrariesOfJailBreaks() {
        for library in [
            "/usr/lib/systemhook.dylib",
            "/cores/binpack/usr/lib/systemhook.dylib",
            "/var/jb/usr/lib/TweakLoader.dylib",
            "/private/preboot/0A1B2C/dopamine-0A1B2C/procursus/usr/lib/libellekit.dylib",
            "/private/preboot/0A1B2C/jb-0A1B2C/procursus/Library/MobileSubstrate/DynamicLibraries/Example.dylib",
            "/private/var/containers/Bundle/Application/.jbroot-0123456789ABCDEF/usr/lib/Example.dylib",
            "/Library/MobileSubstrate/DynamicLibraries/Example.dylib",
            "/Library/Frameworks/CydiaSubstrate.framework/CydiaSubstrate",
            "/usr/lib/TweakInject.dylib",
            "/usr/lib/TweakInject/Example.dylib",
            "/usr/lib/libhooker.dylib",
            "/usr/lib/libsubstitute.0.dylib"
        ] { XCTAssertTrue(JailBreakCheck.isFromJailBreak(library), library) }
    }

    func testAcceptsLibrariesOfAppleAndOfTheApp() {
        for library in [
            "/usr/lib/libSystem.B.dylib",
            "/usr/lib/libMainThreadChecker.dylib",
            "/Developer/usr/lib/libBacktraceRecording.dylib",
            "/System/Library/Frameworks/UIKit.framework/UIKit",
            "/private/preboot/Cryptexes/OS/System/Library/Frameworks/WebKit.framework/WebKit",
            "/private/var/containers/Bundle/Application/0A1B2C3D-0000-0000-0000-000000000000/Example.app/Frameworks/Example.framework/Example",
            "/private/var/containers/Bundle/Application/0A1B2C3D-0000-0000-0000-000000000000/Emulator.app/cores/Example.dylib",
            "/private/var/containers/Bundle/Application/0A1B2C3D-0000-0000-0000-000000000000/Wallet.app/Frameworks/SubstrateSdk.framework/SubstrateSdk"
        ] { XCTAssertFalse(JailBreakCheck.isFromJailBreak(library), library) }

        let loaded = JailBreakCheck.loadedLibraries()
        XCTAssertGreaterThan(loaded.count, 50)
        XCTAssertEqual(loaded.filter(JailBreakCheck.isFromJailBreak), [])
    }

    // MARK: Volumes and writing

    func testReadsTheMountedVolumes() {
        let mounted = JailBreakCheck.mountPoints()
        XCTAssertTrue(mounted.contains("/"), "\(mounted)")
        XCTAssertEqual(mounted.filter(JailBreakCheck.mounts.contains), [])
    }

    func testWritesOnlyWhereItIsAllowedAndCleansUp() throws {
        XCTAssertTrue(JailBreakCheck.canWrite(folder.path))
        XCTAssertEqual(try files.contentsOfDirectory(atPath: folder.path), [])
        XCTAssertFalse(JailBreakCheck.canWrite("/private"))
        XCTAssertFalse(JailBreakCheck.canWrite(folder.path + "/missing"))
    }
}
#endif
