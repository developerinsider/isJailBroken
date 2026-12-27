import IsJailBroken
import SwiftUI

struct ContentView: View {
    /// What the checks find while Dopamine is active, a jailbreak for iOS 15 to 26.
    private static let example = [
        JailBreakSign(kind: .file, path: "/var/jb"),
        JailBreakSign(kind: .file, path: "/usr/lib/systemhook.dylib"),
        JailBreakSign(kind: .library, path: "/usr/lib/systemhook.dylib"),
        JailBreakSign(kind: .mount, path: "/usr/lib")
    ]

    @State private var signs = UIDevice.current.jailBreakSigns
    @State private var isExample = false

    var body: some View {
        ScrollView {
            VStack(spacing: 40) {
                result
                VStack(alignment: .leading, spacing: 20) {
                    ForEach(JailBreakSign.Kind.allCases, id: \.self, content: row)
                }
                buttons
            }
            .padding(24)
            .frame(maxWidth: 480)
            .frame(maxWidth: .infinity)
        }
    }

    private var result: some View {
        VStack(spacing: 8) {
            Image(systemName: signs.isEmpty ? "checkmark.shield.fill" : "exclamationmark.shield.fill")
                .font(.system(size: 72))
                .foregroundColor(signs.isEmpty ? .green : .red)
                .padding(.vertical, 16)
                .accessibilityHidden(true)
            Text(signs.isEmpty ? "Not jailbroken" : "Jailbroken")
                .font(.largeTitle.bold())
            Text(note)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var note: String {
        if isExample { return "This is an example, not your device." }
        if UIDevice.current.isSimulator { return "In the simulator the answer is always no." }
        if ProcessInfo.processInfo.isMacCatalystApp { return "On a Mac the answer is always no." }
        return "\(UIDevice.current.model), \(UIDevice.current.systemName) \(UIDevice.current.systemVersion)"
    }

    private func row(_ kind: JailBreakSign.Kind) -> some View {
        let paths = signs.filter { $0.kind == kind }.map(\.path)
        return HStack(alignment: .top) {
            Text(title(kind))
            Spacer(minLength: 24)
            VStack(alignment: .trailing, spacing: 4) {
                if paths.isEmpty { Text("Nothing found").foregroundColor(.secondary) }
                ForEach(paths, id: \.self) { path in
                    Text(path).font(.callout.monospaced()).foregroundColor(.red).multilineTextAlignment(.trailing)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func title(_ kind: JailBreakSign.Kind) -> String {
        switch kind {
        case .file: return "Files"
        case .library: return "Libraries"
        case .mount: return "System folders"
        case .write: return "Write access"
        }
    }

    private var buttons: some View {
        VStack(spacing: 16) {
            Button {
                signs = UIDevice.current.jailBreakSigns
                isExample = false
            } label: {
                Text("Check again").bold().foregroundColor(.black).frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            Button("Show an example of a jailbreak") {
                signs = Self.example
                isExample = true
            }
            .foregroundColor(.primary)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
