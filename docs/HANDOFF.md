# FrameLab Phase 1 Handoff

## Done
- **Safe point (Step 1):** Verified clean git working tree, created tag `pre-framelab` on `main`, and created branch `phase1-foundation`.
- **Single source of truth (Step 2):** Wrote `docs/FRAMELAB_BRIEF.md` verbatim from the Phase 1 brief.
- **Lean liveboard (Step 3):** Built `tools/liveboard/` (`plan.json`, `report.js`, `server.js`, `index.html`, `package.json`), added `tools/liveboard/state/` to `.gitignore`, started `server.js` detached on `http://localhost:3333`, and verified `/state` responds.
- **Audit & cleanup (Step 4):** Audited upstream repo (`MIT License` in `LICENSE`, zero SPM/CocoaPods/Carthage deps, zero StoreKit paywalls, zero third-party analytics). Documented findings in `docs/ARCHITECTURE.md` (44 lines) and `THIRD_PARTY.md` (`APPROVED_DEPENDENCIES: (none yet)`). Disabled all cloud/API-key/network paths (`GeminiService.swift`, `AIComposeV2CloudAdvisor.swift`, `AIImageEditGateway.swift`, `AISharpenPhotoService.swift`, `PhotoboothAssetManager.swift`), removed `SupportDeveloperView` VietQR/bank donation UI and `AIEngineSettingsView` API-key UI in `SettingsSheetView.swift`, removed remote `AsyncImage` in `PhotoboothEditorSheetView.swift`, and locked `CameraViewModel.useGeminiForAnalysis = false`.
- **Xcode prep & config (Step 5):** Added `Local.xcconfig` to `.gitignore`, committed `Local.xcconfig.example`, and staged `FrameLab/Info.plist`, `FrameLab/FrameLab.entitlements`, `Extensions/LockedCapture/` (`LockedCameraCaptureExtension` shell), `Extensions/PhotosEditor/` (`PHContentEditingController` shell), and `FrameLabCore/` (`Shared/`, `Engine/.gitkeep`, `Pose/.gitkeep`). Skipped `project.pbxproj` edits because `xcodebuild` is unavailable on Windows (`NEEDS XCODE`).
- **Shared contracts & tests (Step 6):** Created `FrameLabCore/Shared/SharedContracts.swift` (`EditParameters` with `-100...100` / `0...100` clamping, `LookPreset`, `FrameStyle`, `CameraMode`, `ExifMetadata`, `CapturedAsset`, `AutoEnhanceResult`, `HapticsService`, `FrameStreaming`, `PoseTemplate`, `PoseAnalysis`, `PlacementHint`), `FrameLabCore/Shared/DeviceGate.swift` (numeric `(major, minor) >= (15, 4)` parsing, `SIMULATOR_MODEL_IDENTIFIER` support, `UnsupportedDeviceView`), and unit tests `FrameLabTests/DeviceGateTests.swift` + `FrameLabTests/EditParametersTests.swift`.
- **Security & gitignore check (Step 8):** Confirmed `Local.xcconfig` and `tools/liveboard/state/` are gitignored, zero secrets or personal Apple Team IDs committed, and `docs/` + `THIRD_PARTY.md` committed.

## In progress
- None on Windows. Remaining Xcode project wiring and initial iOS 26.0 build/test verification must run on macOS (see `NEEDS XCODE`).

## Branches
- `main`: untouched upstream baseline, tagged `pre-framelab`.
- `phase1-foundation`: active Phase 1 handoff branch (left unmerged so `main` stays untouched until macOS `xcodebuild` verification passes).
- **Note on `origin`:** Local `origin` currently points to `https://github.com/emlavankhoahienma-hue/ai-smart-framing-camera.git`. Repoint `origin` to `https://github.com/aashrith287-b/ai-smart-framing-camera.git` before pushing.

## Known issues
- `AISmartFramingCamera.xcodeproj/project.pbxproj` still builds the upstream `AISmartFramingCamera` target (`IPHONEOS_DEPLOYMENT_TARGET = 17.0`, `com.aismartframing.camera`); `FrameLab`, `FrameLabCore`, `LockedCapture`, `PhotosEditor`, and `FrameLabTests` are not wired into `.xcodeproj` yet.
- Upstream `SettingsSheetView.swift` / `FeedbackView.swift` still contain legacy `Align Studio` copy and `FeedbackView.swift` email string (`cskhgopyalignai@gmail.com`) even though Settings navigation links to `FeedbackView` and `SupportDeveloperView` were removed. Agent 3 can replace or delete `FeedbackView.swift` when building `FrameLab/UI/` in Phase 2.
- `AISmartFramingCamera/Info.plist` retains upstream strings/permissions until `FrameLab` target switches to `FrameLab/Info.plist`.

## NEEDS XCODE
Run these on macOS before starting Phase 2 agents:
1. Copy `Local.xcconfig.example` to `Local.xcconfig` and set your `DEVELOPMENT_TEAM` and `FRAMELAB_BUNDLE_ID_PREFIX`.
2. Update `AISmartFramingCamera.xcodeproj` (or replace with `project.yml` + XcodeGen) to define:
   - App target `FrameLab` (iOS 26.0 minimum, Swift 6 toolchain / Swift 5 language mode, `FrameLab/Info.plist`, `FrameLab/FrameLab.entitlements`, App Group `$(FRAMELAB_APP_GROUP)`, reading `Local.xcconfig`).
   - `FrameLabCore` framework (or local Swift package) containing `FrameLabCore/Shared/`, `FrameLabCore/Engine/`, `FrameLabCore/Pose/`, linked by **both** `FrameLab` and `PhotosEditor`.
   - `LockedCapture` extension target (`LockedCameraCaptureExtension`, `Extensions/LockedCapture/`, `Extensions/LockedCapture/LockedCapture.entitlements`).
   - `PhotosEditor` extension target (`PHContentEditingController`, `Extensions/PhotosEditor/`, `Extensions/PhotosEditor/PhotosEditor.entitlements`, linking `FrameLabCore`).
   - `FrameLabTests` unit test bundle linking `FrameLabCore` and compiling `FrameLabTests/DeviceGateTests.swift` and `FrameLabTests/EditParametersTests.swift`.
   - Wire `FrameLab/App` entry (`DeviceGate.isCurrentDeviceSupported` gating `UnsupportedDeviceView` vs main camera view) while preserving existing working camera/Metal sources under `AISmartFramingCamera/` until wrapped/moved by Agent 1/2/3.
3. Verify build & tests on macOS:
   ```bash
   xcodebuild -scheme FrameLab -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO -derivedDataPath .build/dd-orchestrator build
   xcodebuild -scheme FrameLab -destination 'platform=iOS Simulator,name=iPhone 16 Pro' CODE_SIGNING_ALLOWED=NO test
   ```
4. Once `xcodebuild` build + `FrameLabTests` pass on macOS, merge `phase1-foundation` into `main` (or branch Phase 2 from `phase1-foundation`).

## NEEDS DEVICE
- Physical iPhone 15 or newer running iOS 26.0+ for:
  - Camera hardware verification (48MP capture, lens switcher, 60Hz level, dual-cam/Metal viewfinder).
  - `LockedCapture` extension testing via Action Button, Control Center, and Camera Control.
  - `PhotosEditor` extension testing from the Apple Photos app.
  - Physical `DeviceGate` runtime verification (plus Simulator `SIMULATOR_MODEL_IDENTIFIER` verification for supported vs unsupported models).

## Requests
- **Orchestrator (macOS follow-up):** Complete `NEEDS XCODE` steps above, verify `FrameLab` + `FrameLabTests`, and confirm clean build before launching Phase 2 subagents.
- **Agent 1 (`FrameLab/Camera/`, `Extensions/LockedCapture/`):** Wrap/move existing `CameraService` + `PreviewContainerView` (`MetalFilmSimulationRenderer` / `UnifiedMetalColorEngine`) without deleting working camera code; implement `FrameStreaming` (<= 15 fps) and consume `HapticsService`.
- **Agent 2 (`FrameLabCore/Engine/`):** Implement Core Image editing engine (`AutoEnhance`, `LookPreset`, `EditParameters`, `FrameStyle` rendering, full-res export) and document filter mapping in `FrameLabCore/Engine/PARAMETERS.md`.
- **Agent 3 (`FrameLab/UI/`, `Extensions/PhotosEditor/`):** Implement Liquid Glass SwiftUI UI, `HapticsService` implementation, Editor tabs, and `PhotoEditingViewController` reusing `FrameLabCore/Engine`.

## How to start Phase 2
1. Pull `phase1-foundation` onto a Mac with Xcode (iOS 26.0 SDK).
2. Complete the **NEEDS XCODE** checklist above (`Local.xcconfig`, `.xcodeproj` / `project.yml` targets, `xcodebuild` build + `FrameLabTests`).
3. Start the liveboard on the Mac (`nohup node tools/liveboard/server.js >/tmp/liveboard.log 2>&1 &`) and update `tools/liveboard/plan.json` with Phase 2 agent checklists.
4. Read `docs/FRAMELAB_BRIEF.md` and `docs/ARCHITECTURE.md` (do not re-scan the repo), then assign Phase 2 work strictly by the Ownership boundaries in `docs/FRAMELAB_BRIEF.md`.
