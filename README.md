# ARFaceFilter

An iOS app that overlays glasses filters on your face in real time using ARKit face tracking, built with UIKit and SceneKit.

## Features

- Live face tracking with `ARFaceTrackingConfiguration` and `ARSCNView`
- Six glasses filters (`glasses0`–`glasses5`) picked from a horizontal collection view
- Each filter is rendered on a plane sized to the image's aspect ratio
- The selected filter is kept when the face is lost and re-detected
- Capture/preview screen via the camera button

## Requirements

- Xcode with the iOS SDK
- A device that supports ARKit face tracking (TrueDepth camera or A12 Bionic and later).
  On unsupported devices and in the Simulator the app shows a "not supported" message and does not start an AR session.

## Getting Started

1. Clone the repository.
2. Open `ARFaceFilter.xcodeproj` in Xcode. Swift Package Manager resolves the `Gifu` dependency automatically.
3. Select your development team under *Signing & Capabilities*.
4. Build and run on a supported physical device and grant camera access.

## Project Structure

```
ARFaceFilter/
├── App/            AppDelegate, SceneDelegate, Assets.xcassets
├── Cofig/          Constants
├── Extensions/     UIKit/Foundation helpers
└── Views/
    ├── ViewControllers/   ViewController (AR filter), PreviewVC
    ├── Storyboards/       LaunchScreen
    └── GlassCollectionViewCell.swift
```

## Adding a Filter

1. Add an image set named `glassesN` to `Assets.xcassets` (transparent PNG works best).
2. Append `"glassesN"` to the `assets` array in `ViewController.swift`.
