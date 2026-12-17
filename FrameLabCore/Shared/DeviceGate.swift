import Foundation
#if canImport(SwiftUI)
import SwiftUI
#endif

/// Enforces the iPhone 15 and newer hardware requirement (`iPhone<major>,<minor>` >= `(15, 4)`).
public enum DeviceGate {
    public struct MachineVersion: Equatable, Comparable, Sendable {
        public let major: Int
        public let minor: Int

        public init(major: Int, minor: Int) {
            self.major = major
            self.minor = minor
        }

        public static func < (lhs: MachineVersion, rhs: MachineVersion) -> Bool {
            if lhs.major != rhs.major { return lhs.major < rhs.major }
            return lhs.minor < rhs.minor
        }
    }

    /// iPhone 15 (`iPhone15,4`) and iPhone 15 Plus (`iPhone15,5`) begin at `(15, 4)`.
    public static let minimumSupportedVersion = MachineVersion(major: 15, minor: 4)

    /// Parses `"iPhone<major>,<minor>"` numerically. Returns `nil` for non-iPhone or malformed identifiers.
    public static func parseMachineIdentifier(_ identifier: String) -> MachineVersion? {
        let trimmed = identifier.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.hasPrefix("iPhone") else { return nil }
        let suffix = trimmed.dropFirst("iPhone".count)
        let parts = suffix.split(separator: ",", omittingEmptySubsequences: false)
        guard parts.count == 2,
              let major = Int(parts[0]),
              let minor = Int(parts[1]),
              parts[0].allSatisfy(\.isNumber),
              parts[1].allSatisfy(\.isNumber),
              major >= 0,
              minor >= 0 else {
            return nil
        }
        return MachineVersion(major: major, minor: minor)
    }

    /// Evaluates support purely by numeric `(major, minor)` comparison against `(15, 4)`.
    public static func isSupported(identifier: String) -> Bool {
        guard let version = parseMachineIdentifier(identifier) else { return false }
        return version >= minimumSupportedVersion
    }

    /// Returns the runtime hardware identifier, reading `SIMULATOR_MODEL_IDENTIFIER` on Simulator.
    public static func currentMachineIdentifier() -> String {
        #if targetEnvironment(simulator)
        return ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] ?? ""
        #else
        var systemInfo = utsname()
        uname(&systemInfo)
        return withUnsafePointer(to: &systemInfo.machine) { ptr in
            ptr.withMemoryRebound(to: CChar.self, capacity: Int(_SYS_NAMELEN)) { cString in
                String(cString: cString)
            }
        }
        #endif
    }

    public static var isCurrentDeviceSupported: Bool {
        isSupported(identifier: currentMachineIdentifier())
    }

    public static var currentDeviceLabel: String {
        let id = currentMachineIdentifier()
        return id.isEmpty ? "iPhone" : id
    }
}

#if canImport(SwiftUI)
public struct UnsupportedDeviceView: View {
    public let identifier: String

    public init(identifier: String = DeviceGate.currentMachineIdentifier()) {
        self.identifier = identifier
    }

    public var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 14) {
                Image(systemName: "iphone.slash")
                    .font(.system(size: 40, weight: .light))
                    .foregroundStyle(.white.opacity(0.85))
                Text("Unsupported Device")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.white)
                Text("FrameLab requires iPhone 15 or newer (iPhone15,4 or later) running iOS 26.0+.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
                if !identifier.isEmpty {
                    Text("Detected: \(identifier)")
                        .font(.caption.monospaced())
                        .foregroundStyle(.white.opacity(0.45))
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
#endif
