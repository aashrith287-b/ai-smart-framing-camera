import CoreGraphics
import CoreVideo
import Foundation

// MARK: - EditParameters

/// Non-destructive editing parameters shared identically between the main app and PhotosEditor extension.
/// Signed tonal/color parameters are clamped to `-100...100`; additive film effects are clamped to `0...100`.
public struct EditParameters: Codable, Equatable, Hashable, Sendable {
    public static let signedRange: ClosedRange<Double> = -100...100
    public static let effectRange: ClosedRange<Double> = 0...100

    public var exposure: Double {
        didSet { exposure = Self.clamp(exposure, to: Self.signedRange) }
    }
    public var highlights: Double {
        didSet { highlights = Self.clamp(highlights, to: Self.signedRange) }
    }
    public var shadows: Double {
        didSet { shadows = Self.clamp(shadows, to: Self.signedRange) }
    }
    public var contrast: Double {
        didSet { contrast = Self.clamp(contrast, to: Self.signedRange) }
    }
    public var warmth: Double {
        didSet { warmth = Self.clamp(warmth, to: Self.signedRange) }
    }
    public var vibrance: Double {
        didSet { vibrance = Self.clamp(vibrance, to: Self.signedRange) }
    }
    public var fade: Double {
        didSet { fade = Self.clamp(fade, to: Self.effectRange) }
    }
    public var glow: Double {
        didSet { glow = Self.clamp(glow, to: Self.effectRange) }
    }
    public var grain: Double {
        didSet { grain = Self.clamp(grain, to: Self.effectRange) }
    }

    public static let `default` = EditParameters()

    public init(
        exposure: Double = 0,
        highlights: Double = 0,
        shadows: Double = 0,
        contrast: Double = 0,
        warmth: Double = 0,
        vibrance: Double = 0,
        fade: Double = 0,
        glow: Double = 0,
        grain: Double = 0
    ) {
        self.exposure = Self.clamp(exposure, to: Self.signedRange)
        self.highlights = Self.clamp(highlights, to: Self.signedRange)
        self.shadows = Self.clamp(shadows, to: Self.signedRange)
        self.contrast = Self.clamp(contrast, to: Self.signedRange)
        self.warmth = Self.clamp(warmth, to: Self.signedRange)
        self.vibrance = Self.clamp(vibrance, to: Self.signedRange)
        self.fade = Self.clamp(fade, to: Self.effectRange)
        self.glow = Self.clamp(glow, to: Self.effectRange)
        self.grain = Self.clamp(grain, to: Self.effectRange)
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            exposure: try c.decodeIfPresent(Double.self, forKey: .exposure) ?? 0,
            highlights: try c.decodeIfPresent(Double.self, forKey: .highlights) ?? 0,
            shadows: try c.decodeIfPresent(Double.self, forKey: .shadows) ?? 0,
            contrast: try c.decodeIfPresent(Double.self, forKey: .contrast) ?? 0,
            warmth: try c.decodeIfPresent(Double.self, forKey: .warmth) ?? 0,
            vibrance: try c.decodeIfPresent(Double.self, forKey: .vibrance) ?? 0,
            fade: try c.decodeIfPresent(Double.self, forKey: .fade) ?? 0,
            glow: try c.decodeIfPresent(Double.self, forKey: .glow) ?? 0,
            grain: try c.decodeIfPresent(Double.self, forKey: .grain) ?? 0
        )
    }

    public static func clamp(_ value: Double, to range: ClosedRange<Double>) -> Double {
        if value.isNaN { return 0 }
        if value <= range.lowerBound { return range.lowerBound }
        if value >= range.upperBound { return range.upperBound }
        return value
    }
}

// MARK: - LookPreset

public enum LookPreset: String, CaseIterable, Codable, Identifiable, Sendable {
    case clean
    case dusk
    case sienna
    case archive

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .clean: return "Clean"
        case .dusk: return "Dusk"
        case .sienna: return "Sienna"
        case .archive: return "Archive"
        }
    }

    /// Starting-point EditParameters for each Look preset.
    public var defaultParameters: EditParameters {
        switch self {
        case .clean:
            return EditParameters(contrast: 10, vibrance: 8)
        case .dusk:
            return EditParameters(highlights: -20, warmth: 49, fade: 20, glow: 19, grain: 25)
        case .sienna:
            return EditParameters(shadows: -15, contrast: 15, warmth: 30, fade: 10)
        case .archive:
            return EditParameters(shadows: 5, vibrance: -20, fade: 30, grain: 20)
        }
    }

    /// Archive applies a subtle cool-green shift to black/shadow tones in the Core Image engine.
    public var hasCoolGreenBlacks: Bool {
        self == .archive
    }
}

// MARK: - FrameStyle

public enum FrameStyle: Codable, Equatable, Hashable, Sendable {
    case plain
    case white
    case specs(showDateStamp: Bool, brandText: String)
    case polaroid

    public static func defaultBrandText(deviceModel: String) -> String {
        "Shot on \(deviceModel)"
    }

    public static func specs(
        showDateStamp: Bool = true,
        deviceModel: String = DeviceGate.currentDeviceLabel
    ) -> FrameStyle {
        .specs(showDateStamp: showDateStamp, brandText: defaultBrandText(deviceModel: deviceModel))
    }
}

// MARK: - CameraMode

/// Capture mode. Person mode is a toggle layered on `.photo`, not a third mode.
public enum CameraMode: String, CaseIterable, Codable, Equatable, Sendable {
    case photo
    case video
}

// MARK: - Capture & Auto-Enhance Contracts

public struct ExifMetadata: Codable, Equatable, Sendable {
    public var model: String?
    public var focalLength35mm: Double?
    public var aperture: Double?
    public var shutterSpeed: Double?
    public var iso: Int?
    public var date: Date?

    public init(
        model: String? = nil,
        focalLength35mm: Double? = nil,
        aperture: Double? = nil,
        shutterSpeed: Double? = nil,
        iso: Int? = nil,
        date: Date? = nil
    ) {
        self.model = model
        self.focalLength35mm = focalLength35mm
        self.aperture = aperture
        self.shutterSpeed = shutterSpeed
        self.iso = iso
        self.date = date
    }
}

public struct CapturedAsset: @unchecked Sendable {
    public var id: UUID
    public var image: CGImage
    public var rawData: Data?
    public var exif: ExifMetadata?
    public var capturedAt: Date
    public var mode: CameraMode

    public init(
        id: UUID = UUID(),
        image: CGImage,
        rawData: Data? = nil,
        exif: ExifMetadata? = nil,
        capturedAt: Date = Date(),
        mode: CameraMode = .photo
    ) {
        self.id = id
        self.image = image
        self.rawData = rawData
        self.exif = exif
        self.capturedAt = capturedAt
        self.mode = mode
    }
}

public struct AutoEnhanceResult: @unchecked Sendable {
    public var image: CGImage
    public var parameters: EditParameters

    public init(image: CGImage, parameters: EditParameters) {
        self.image = image
        self.parameters = parameters
    }
}

// MARK: - Haptics & Frame Streaming Protocols

public enum HapticImpactStyle: Equatable, Sendable {
    case light
    case medium
}

/// Implemented in Phase 2 by Agent 3 and consumed by Agent 1.
@MainActor
public protocol HapticsService: AnyObject {
    func selection()
    func impact(_ style: HapticImpactStyle)
    func levelDetent()
    func shutter()
}

public struct StreamedCameraFrame: @unchecked Sendable {
    public var pixelBuffer: CVPixelBuffer
    public var timestamp: TimeInterval
    public var orientationRawValue: UInt32

    public init(
        pixelBuffer: CVPixelBuffer,
        timestamp: TimeInterval,
        orientationRawValue: UInt32 = 1
    ) {
        self.pixelBuffer = pixelBuffer
        self.timestamp = timestamp
        self.orientationRawValue = orientationRawValue
    }
}

/// Provides a throttled AsyncStream of camera frames (capped at 15 fps) for Pose Coach.
public protocol FrameStreaming: AnyObject, Sendable {
    func frameStream(maxFPS: Int) -> AsyncStream<StreamedCameraFrame>
}

public extension FrameStreaming {
    static var defaultMaxFPS: Int { 15 }

    func frameStream() -> AsyncStream<StreamedCameraFrame> {
        frameStream(maxFPS: Self.defaultMaxFPS)
    }
}

// MARK: - Pose Coach Contracts (Phase 3)

public enum PoseGroupKind: String, CaseIterable, Codable, Equatable, Sendable {
    case solo
    case duo
    case group
}

public enum PoseFraming: String, CaseIterable, Codable, Equatable, Sendable {
    case full
    case threeQuarter
    case half
}

/// Normalized 2D joint coordinate in `0...1` image space.
public struct NormalizedPoint: Codable, Equatable, Hashable, Sendable {
    public var x: Double {
        didSet { x = Self.clampUnit(x) }
    }
    public var y: Double {
        didSet { y = Self.clampUnit(y) }
    }

    public init(x: Double, y: Double) {
        self.x = Self.clampUnit(x)
        self.y = Self.clampUnit(y)
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            x: try c.decode(Double.self, forKey: .x),
            y: try c.decode(Double.self, forKey: .y)
        )
    }

    private static func clampUnit(_ value: Double) -> Double {
        EditParameters.clamp(value, to: 0...1)
    }
}

public struct PoseTemplate: Codable, Equatable, Identifiable, Sendable {
    public var id: String
    public var name: String
    public var group: PoseGroupKind
    public var tags: [String]
    public var framing: PoseFraming
    /// Normalized `0...1` coordinates keyed by Vision body joint identifier.
    public var joints: [String: NormalizedPoint]
    public var instruction: String
    public var flatteringTip: String

    public init(
        id: String,
        name: String,
        group: PoseGroupKind,
        tags: [String] = [],
        framing: PoseFraming,
        joints: [String: NormalizedPoint],
        instruction: String,
        flatteringTip: String
    ) {
        self.id = id
        self.name = name
        self.group = group
        self.tags = tags
        self.framing = framing
        self.joints = joints
        self.instruction = instruction
        self.flatteringTip = flatteringTip
    }
}

public struct PoseAnalysis: Equatable, Sendable {
    public var peopleCount: Int
    public var groupKind: PoseGroupKind
    public var subjectRects: [CGRect]
    public var joints: [[String: NormalizedPoint]]

    public init(
        peopleCount: Int,
        groupKind: PoseGroupKind,
        subjectRects: [CGRect],
        joints: [[String: NormalizedPoint]]
    ) {
        self.peopleCount = max(0, peopleCount)
        self.groupKind = groupKind
        self.subjectRects = subjectRects
        self.joints = joints
    }
}

public enum PlacementHintKind: String, Codable, Equatable, Sendable {
    case distance
    case framing
    case alignment
    case posture
}

public enum PlacementArrow: String, Codable, Equatable, Sendable {
    case left
    case right
    case up
    case down
    case closer
    case back
}

public struct PlacementHint: Codable, Equatable, Sendable {
    public var kind: PlacementHintKind
    public var text: String
    public var arrow: PlacementArrow?

    public init(kind: PlacementHintKind, text: String, arrow: PlacementArrow? = nil) {
        self.kind = kind
        self.text = text
        self.arrow = arrow
    }
}
