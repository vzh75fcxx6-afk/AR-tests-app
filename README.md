# Hotel Mural AR

An iOS augmented reality app that transforms hotel murals into interactive Instagram-worthy moments using ARKit image tracking.

## Features

- **Image Tracking**: Automatically detects and tracks hotel murals using ARKit
- **AR Overlays**: Displays animated 3D content, text, and effects on detected murals
- **Photo Capture**: Take photos of AR experiences for sharing on social media
- **Instagram Ready**: Optimized for creating shareable moments
- **Multiple Murals**: Track up to 3 murals simultaneously
- **Animated Effects**: Floating particles and metallic frames enhance each mural

## Requirements

- iOS 16.0+
- Xcode 15.0+
- iPhone with ARKit support (iPhone 6s and later)
- Swift 5.0+

## Project Structure

```
HotelMuralAR/
├── HotelMuralARApp.swift      # App entry point
├── ContentView.swift           # Main UI with camera controls
├── ARViewContainer.swift       # ARKit integration and image tracking
├── ARViewModel.swift           # State management and photo capture
├── Info.plist                  # App permissions and configuration
└── Assets.xcassets/
    ├── AppIcon.appiconset/     # App icon
    └── MuralImages.arresourcegroup/  # AR reference images
        ├── mural1.arreferenceimage/
        ├── mural2.arreferenceimage/
        └── mural3.arreferenceimage/
```

## Setup Instructions

### 1. Open in Xcode

Open `HotelMuralAR.xcodeproj` in Xcode 15 or later.

### 2. Add Mural Reference Images

To track the hotel's murals, you need to add reference images:

1. In Xcode, open `Assets.xcassets`
2. Navigate to `MuralImages` AR Resource Group
3. For each mural (mural1, mural2, mural3):
   - Click on the reference image
   - Drag and drop the actual mural photo (JPG/PNG)
   - Set the physical width of the mural in meters (default: 0.5m)
   - Give it a descriptive name (e.g., "lobby-wall", "hallway-art")

**Image Requirements:**
- High resolution (at least 1024x1024 pixels)
- Good contrast and distinctive features
- Avoid motion blur or reflections
- Physical size should match real mural dimensions

### 3. Configure Code Signing

1. Select the project in Xcode
2. Go to "Signing & Capabilities"
3. Select your development team
4. Update bundle identifier if needed: `com.hotel.muralAR`

### 4. Build and Run

1. Connect your iPhone
2. Select your device in Xcode
3. Press Cmd+R to build and run

## Usage

1. **Launch the app** - Camera permission will be requested
2. **Point at a mural** - The app will detect registered murals
3. **See AR content** - 3D text, particles, and frames appear on the mural
4. **Take a photo** - Tap the capture button to save your AR moment
5. **Share** - Use the share button to post to Instagram or other platforms

## Customizing AR Content

### Change Text Labels

In `ARViewContainer.swift`, locate the `createContent` function around line 120:

```swift
let textMesh = MeshResource.generateText(
    "✨ " + muralName.uppercased() + " ✨",
    extrusionDepth: 0.02,
    font: .systemFont(ofSize: 0.1, weight: .bold),
    // ...
)
```

### Adjust Particle Effects

Modify particle count and behavior around line 143:

```swift
for i in 0..<10 {  // Change particle count
    let sphere = MeshResource.generateSphere(radius: 0.02)
    // ...
}
```

### Change Colors

Update colors throughout `createContent`:

```swift
let textMaterial = SimpleMaterial(color: .systemPink, isMetallic: true)
let particleMaterial = SimpleMaterial(color: UIColor.systemPink.withAlphaComponent(0.7), isMetallic: false)
let frameColor = UIColor.systemGold
```

### Add Custom 3D Models

To use USDZ models instead of procedural geometry:

```swift
// Load a 3D model
if let modelEntity = try? Entity.load(named: "MyModel.usdz") {
    modelEntity.position = SIMD3(x: 0, y: 0, z: 0.1)
    containerEntity.addChild(modelEntity)
}
```

Place USDZ files in the project and add them to the target.

## Adding More Murals

1. In Xcode, select `MuralImages.arresourcegroup`
2. Right-click and select "New AR Reference Image"
3. Name it (e.g., "mural4")
4. Add your image and set physical width
5. Update `maximumNumberOfTrackedImages` in `ARViewContainer.swift:42`:

```swift
configuration.maximumNumberOfTrackedImages = 4  // Increase as needed
```

## Troubleshooting

### Mural Not Detected

- Ensure reference image matches the actual mural
- Check lighting conditions (avoid direct glare)
- Verify physical size is correctly set
- Make sure mural has sufficient detail/texture
- Stand 1-3 meters away from the mural

### App Crashes on Launch

- Check that camera permissions are granted
- Verify device supports ARKit
- Check Xcode console for error messages

### Poor Tracking Performance

- Reduce `maximumNumberOfTrackedImages`
- Simplify AR content (fewer particles/models)
- Ensure good lighting in the venue

## Deployment

### TestFlight

1. Archive the app (Product > Archive)
2. Upload to App Store Connect
3. Invite hotel staff for testing

### App Store

1. Prepare marketing materials
2. Update Info.plist descriptions
3. Submit for review through App Store Connect

## Future Enhancements

- [ ] Video recording capability
- [ ] Social media deep links
- [ ] Analytics tracking
- [ ] Custom AR filters
- [ ] Sound effects and music
- [ ] Multi-language support
- [ ] Hotel information overlays
- [ ] Scavenger hunt mode

## License

Copyright 2024. All rights reserved.

## Support

For issues or questions, contact the development team.
