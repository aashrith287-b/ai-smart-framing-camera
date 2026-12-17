# FrameLab Brief

## Hard rules
- iPhone only. iOS 26.0 minimum. Build against the SDK installed in Xcode and use only APIs present in it. iOS 27-only APIs only if they exist in that SDK, behind #available.
- Swift 6 toolchain, Swift 5 language mode unless the fork is already strict-concurrency clean.
- Devices: iPhone 15 and newer. DeviceGate parses the machine identifier numerically as (major, minor) and requires >= (15,4). Never compare strings. In the simulator, read SIMULATOR_MODEL_IDENTIFIER. Unsupported devices see a clean explanatory screen.
- No paywalls, analytics, API keys, network calls or Android code. Everything runs on-device.
- Dependencies: Apple frameworks first. Third-party packages only if MIT/BSD/Apache-2.0, pinned to exact versions, with no network/analytics code, and recorded in THIRD_PARTY.md. Never add GPL/AGPL/LGPL or unlicensed code.
- The repo must stay open-source ready: no secrets, no personal team/bundle IDs, original or properly licensed assets only.

## Ownership (each agent edits only its own paths; needs elsewhere go in HANDOFF.md under "Requests")
- Orchestrator: project file, entitlements, App Group, FrameLab/App entry, FrameLabCore/Shared, docs/.
- Agent 1: FrameLab/Camera/, Extensions/LockedCapture/
- Agent 2: FrameLabCore/Engine/
- Agent 3: FrameLab/UI/, Extensions/PhotosEditor/
- Phase 3 agents: FrameLabCore/Pose/ and FrameLab/UI/Pose/ (assigned in the Phase 3 prompt)

## Features that must keep working in every phase
- Camera: full-screen viewfinder, rule-of-thirds grid, lens switcher, 48MP capture, draw-to-frame zoom, 60Hz level, PHOTO | VIDEO toggle (photo-first).
- Engine: Auto-Enhance, Looks, Adjust, Effects, Frames, full-resolution export.
- UI: Liquid Glass SwiftUI, Editor (Auto wand, hold-to-compare, Looks/Adjust/Effects/Frames tabs).
- Extensions: LockedCameraCapture (Action Button, Control Center, Camera Control), Photos Editing Extension reusing FrameLabCore/Engine.
- Pose Coach (Phase 3): Person mode.

## Contracts (SharedContracts.swift)
- EditParameters (all Double, clamped): exposure, highlights, shadows, contrast, warmth, vibrance -100...100; fade, glow, grain 0...100. Default 0.
- LookPreset: Clean {contrast 10, vibrance 8}; Dusk {warmth 49, highlights -20, glow 19, grain 25, fade 20}; Sienna {warmth 30, shadows -15, contrast 15, fade 10}; Archive {vibrance -20, fade 30, grain 20, shadows 5, slightly cool-green blacks}. Values are starting points.
- FrameStyle: plain, white, specs(showDateStamp, brandText), polaroid. brandText is user-editable; default "Shot on <device model>".
- CameraMode: photo, video. (Person mode is a toggle layered on photo, not a third mode.)
- CapturedAsset, ExifMetadata (model, focalLength35mm, aperture, shutterSpeed, iso, date; all optional), AutoEnhanceResult (image + EditParameters).
- HapticsService protocol (selection, impact(.light|.medium), levelDetent, shutter). Implemented in Phase 2 by Agent 3, consumed by Agent 1.
- FrameStreaming protocol: throttled AsyncStream of camera frames (max 15 fps) for Pose Coach.
- Pose contracts: PoseTemplate {id, name, group (solo|duo|group), tags, framing (full|threeQuarter|half), joints normalized 0...1 for Vision's body joints, instruction, flatteringTip}; PoseAnalysis {peopleCount, groupKind, subjectRects, joints per person}; PlacementHint {kind, text, arrow?}.
- Engine documents how each EditParameter maps to Core Image filters in Engine/PARAMETERS.md so the app and the Photos extension render identically.

## Pose Coach Groundwork (Phase 3)
- Person mode (camera toggle) uses on-device Vision only (verify body-pose API in the installed SDK) to detect Solo / Duo / Group and suggest placement and poses from a bundled ORIGINAL pose library.
- "Import Reference" keeps only the normalized skeleton and discards the photo; never comments on bodies or looks, no face recognition, nothing saved or uploaded.
