MIT License

# FrameLab Architecture & Upstream Audit

## Upstream License
- `LICENSE` at repo root: **MIT License** (`Copyright (c) 2026 Van Khoa - Ace4youblade`). Open-source compatible.

## Xcode Targets & Folders
- `AISmartFramingCamera.xcodeproj` defines 1 native iOS app target:
  - `AISmartFramingCamera` (`IPHONEOS_DEPLOYMENT_TARGET = 17.0`, `SWIFT_VERSION = 5.0`, `PRODUCT_BUNDLE_IDENTIFIER = com.aismartframing.camera`, `DEVELOPMENT_TEAM = ""`, bridging header `AISmartFramingCamera/Services/NativeTrackingCore.h`).
- Source folders under `AISmartFramingCamera/`:
  - `App/` (`AISmartFramingCameraApp.swift` SwiftUI `@main` + `AppIntents`)
  - `Models/` (`FramingModels.swift`, `CameraFeatureGate.swift`, `PhotoDarkroomModels.swift`, `PhotographicStyleModels.swift`, `AIComposeV2Models.swift`, `PhotoboothModels.swift`, etc.)
  - `Services/` (`CameraService.swift`, `UnifiedMetalColorEngine.swift`, `FilmFilterEngine.swift`, `FilmSimulations/`, `PhotoDarkroomRenderEngine.swift`, `DirectRAWMetalEngine.swift`, `HorizonLevelerService.swift`, `HorizonLock360Engine.swift`, `HapticFeedbackService.swift`, `DeviceMotionService.swift`, C++/Obj-C bridges `Native*.h/.cpp`, `.metal` shaders)
  - `ViewModels/` (`CameraViewModel.swift`)
  - `Views/` (`CameraMainView.swift`, `CameraPreviewView.swift`, `CameraControlsView.swift`, `CapturedPhotoPreviewView.swift`, `PhotoDarkroomControlsView.swift`, `SettingsSheetView.swift`, etc.)
  - `Assets.xcassets/`, `Resources/` (`LUTs/`, `Noise/`, `CameraIcons/`)
- Other repo folders: `models/` (PyTorch/CoreML scripts & weights), `tests/` (Swift & C++ regression files), `tools/` (`eval/`, `liveboard/`), `web/` (upstream landing PWA), `docs/`, `AUDIT/`.

## Camera & Metal Viewfinder Pipeline
- `CameraService` (`AISmartFramingCamera/Services/CameraService.swift`) owns `AVCaptureSession`, `AVCaptureVideoDataOutput`, and optional multi-cam `AVCaptureMultiCamSession` layers (`multiCamPrimaryPreviewLayer`, `secondaryPreviewLayer`), plus photo/RAW/video capture and lens switching.
- `PreviewContainerView` (`AISmartFramingCamera/Views/CameraPreviewView.swift`) uses `AVCaptureVideoPreviewLayer` as its backing `layerClass` for zero-overhead default preview.
- When color grading, photographic styles, film tuning, light leaks, 0.5x ultrawide warp, or horizon lock are active, `PreviewContainerView.updateMetalPreviewState(...)` unhides and unpauses a 60fps `MTKView` (`bgra8Unorm`, `framebufferOnly = false`) driven by `MetalFilmSimulationRenderer` and `UnifiedMetalColorEngine` (`CVPixelBuffer` -> Metal drawable single-pass GPU render).
- `setHibernating(_:)` pauses `MTKView` without mutating `AVCaptureConnection.isEnabled` on the main thread to avoid FigCapture lock races.

## SPM & Third-Party Dependencies
- **SPM packages:** None (`0` `XCRemoteSwiftPackageReference` entries; `0` CocoaPods/Carthage).
- **Retained bundled model artifacts/references** (see `THIRD_PARTY.md`):
  - `models/SAMP-Net-LICENSE.txt`: MIT License (BCMI)
  - `models/Charm-LICENSE.txt`: Apache License 2.0
  - `models/yolov26-engine/`: local CoreML/PyTorch scripts and weights (no external SPM code)

## Broken / Missing for FrameLab (Tracked in `docs/HANDOFF.md`)
- `AISmartFramingCamera.xcodeproj` still targets `AISmartFramingCamera` (`iOS 17.0`), missing `FrameLab` (`iOS 26.0`), `FrameLabCore` (`Shared/`, `Engine/`, `Pose/`), `LockedCapture`, `PhotosEditor`, `FrameLabTests`, App Group entitlements, and `Local.xcconfig` wiring (`NEEDS XCODE` on Windows).
- `AISmartFramingCamera/Info.plist` uses upstream display name (`AlignAI Studio`), lacks `NSMotionUsageDescription`, and contains unneeded `NSContactsUsageDescription` / `NSCalendars*` / `LSApplicationQueriesSchemes`.
- `FrameLabCore/` targets & files are staged in `FrameLabCore/` + `FrameLabTests/` in Phase 1, pending Xcode target creation on macOS.

## Paywalls, Analytics, API Keys & Network Audit (Cleaned in Phase 1)
- **Paywalls / StoreKit:** None found (`0` StoreKit/RevenueCat references). Removed upstream `SupportDeveloperView` VietQR `AsyncImage` donation screen & MB Bank details from `SettingsSheetView.swift`.
- **Analytics:** None found (`0` Firebase/Mixpanel/Amplitude/Sentry/Crashlytics). Existing `telemetry` symbols are purely local `RealtimeHistogramEngine` / `CameraLogger` diagnostics.
- **API Keys & Network Calls (Disabled/Removed in Phase 1):**
  - `GeminiService.swift`: stubbed `NetworkMonitor` (`NWPathMonitor` removed, offline), stubbed `KeychainHelper` (`SecItem*` removed, no-op), disabled `apiKey`/`hasAPIKey`/`urlSession` calls (`fetchAvailableModels`, `testAPIKey`, `executeModelCall`, `analyzeDarkroomPhotoEdit`).
  - `AIComposeV2CloudAdvisor.swift`, `AIImageEditGateway.swift`, `AISharpenPhotoService.swift`, `PhotoboothAssetManager.swift`: removed `URLSession` cloud requests; on-device paths preserved.
  - `SettingsSheetView.swift`, `PhotoboothEditorSheetView.swift`, `CameraViewModel.swift`: removed API key UI, cloud test UI, remote `AsyncImage` previews, and locked `useGeminiForAnalysis = false`.
