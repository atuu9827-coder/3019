# 3015 — Filza-style File Manager

A SwiftUI starter project for an iPhone file manager with a dark interface.

## Included
- Browse the app's Documents directory
- Create folders
- Import files through the iOS document picker
- Search visible items
- Rename and delete app-managed items
- Share/export a selected item

## Build
1. Open `3015.xcodeproj` in Xcode on a Mac.
2. Select the `3015` app target.
3. Set your own Bundle Identifier (for example, `com.example.3015`).
4. Select an iOS device or simulator and build.
5. For an IPA, use Xcode's Archive workflow and sign with an appropriate certificate/profile, or use a compatible TrollStore packaging/signing workflow for a device that supports TrollStore.

## Important limitations
- This app can access its own app container and files the user explicitly imports or selects. It is **not** a jailbreak/root file browser and cannot browse protected iOS system folders.
- TrollStore is not supported on every iOS version. iOS 15–27 is not a single supported range; check the exact device/iOS version against TrollStore's current compatibility information.
- This source project is not a pre-signed IPA. An IPA must be built and packaged, and installation depends on device compatibility and signing method.
