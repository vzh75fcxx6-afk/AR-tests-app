//
//  ARViewContainer.swift
//  HotelMuralAR
//
//  SwiftUI wrapper for ARKit view with image tracking
//

import SwiftUI
import RealityKit
import ARKit

struct ARViewContainer: UIViewRepresentable {
    @ObservedObject var viewModel: ARViewModel

    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        viewModel.arView = arView

        // Configure AR session
        let configuration = ARImageTrackingConfiguration()

        // Load reference images for mural tracking
        if let referenceImages = ARReferenceImage.referenceImages(
            inGroupNamed: "MuralImages",
            bundle: nil
        ) {
            configuration.trackingImages = referenceImages
            configuration.maximumNumberOfTrackedImages = 3
        }

        // Set up session delegate
        context.coordinator.arView = arView
        arView.session.delegate = context.coordinator

        // Run the session
        arView.session.run(configuration)

        return arView
    }

    func updateUIView(_ uiView: ARView, context: Context) {
        // Updates handled by view model
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(viewModel: viewModel)
    }

    class Coordinator: NSObject, ARSessionDelegate {
        var viewModel: ARViewModel
        var arView: ARView?
        var trackedImages: [UUID: AnchorEntity] = [:]

        init(viewModel: ARViewModel) {
            self.viewModel = viewModel
        }

        func session(_ session: ARSession, didAdd anchors: [ARAnchor]) {
            for anchor in anchors {
                guard let imageAnchor = anchor as? ARImageAnchor else { continue }

                // Notify tracking started
                DispatchQueue.main.async {
                    self.viewModel.isTracking = true
                }

                // Create AR content for this mural
                addARContent(for: imageAnchor)
            }
        }

        func session(_ session: ARSession, didUpdate anchors: [ARAnchor]) {
            for anchor in anchors {
                guard let imageAnchor = anchor as? ARImageAnchor else { continue }

                // Update tracking status
                if imageAnchor.isTracked {
                    DispatchQueue.main.async {
                        self.viewModel.isTracking = true
                    }
                }
            }
        }

        func session(_ session: ARSession, didRemove anchors: [ARAnchor]) {
            for anchor in anchors {
                guard let imageAnchor = anchor as? ARImageAnchor else { continue }

                // Remove AR content
                if let anchorEntity = trackedImages[imageAnchor.identifier] {
                    anchorEntity.removeFromParent()
                    trackedImages.removeValue(forKey: imageAnchor.identifier)
                }

                // Update tracking status
                if trackedImages.isEmpty {
                    DispatchQueue.main.async {
                        self.viewModel.isTracking = false
                    }
                }
            }
        }

        private func addARContent(for imageAnchor: ARImageAnchor) {
            guard let arView = arView else { return }

            // Create anchor entity
            let anchorEntity = AnchorEntity(anchor: imageAnchor)

            // Get the mural name to determine which content to show
            let muralName = imageAnchor.referenceImage.name ?? "unknown"

            // Create AR content based on mural
            let content = createContent(for: muralName, imageSize: imageAnchor.referenceImage.physicalSize)
            anchorEntity.addChild(content)

            // Add to scene
            arView.scene.addAnchor(anchorEntity)

            // Store for later removal
            trackedImages[imageAnchor.identifier] = anchorEntity
        }

        private func createContent(for muralName: String, imageSize: CGSize) -> Entity {
            let containerEntity = Entity()

            // Create a 3D text label
            let textMesh = MeshResource.generateText(
                "✨ " + muralName.uppercased() + " ✨",
                extrusionDepth: 0.02,
                font: .systemFont(ofSize: 0.1, weight: .bold),
                containerFrame: .zero,
                alignment: .center,
                lineBreakMode: .byTruncatingTail
            )

            let textMaterial = SimpleMaterial(color: .systemPink, isMetallic: true)
            let textEntity = ModelEntity(mesh: textMesh, materials: [textMaterial])

            // Position text above the image
            textEntity.position = SIMD3(x: 0, y: Float(imageSize.height / 2) + 0.15, z: 0.05)
            containerEntity.addChild(textEntity)

            // Create floating particles effect
            for i in 0..<10 {
                let sphere = MeshResource.generateSphere(radius: 0.02)
                let material = SimpleMaterial(color: UIColor.systemPink.withAlphaComponent(0.7), isMetallic: false)
                let particleEntity = ModelEntity(mesh: sphere, materials: [material])

                // Random position around the mural
                let x = Float.random(in: -Float(imageSize.width / 2)...Float(imageSize.width / 2))
                let y = Float.random(in: 0...Float(imageSize.height))
                let z = Float.random(in: 0...0.1)

                particleEntity.position = SIMD3(x: x, y: y, z: z)

                // Add animation
                animateParticle(particleEntity, delay: Double(i) * 0.2)

                containerEntity.addChild(particleEntity)
            }

            // Create a decorative frame
            let frameThickness: Float = 0.02
            let frameDepth: Float = 0.01
            let frameColor = UIColor.systemGold

            // Top bar
            let topBar = ModelEntity(
                mesh: .generateBox(
                    width: Float(imageSize.width) + frameThickness * 2,
                    height: frameThickness,
                    depth: frameDepth
                ),
                materials: [SimpleMaterial(color: frameColor, isMetallic: true)]
            )
            topBar.position = SIMD3(x: 0, y: Float(imageSize.height / 2) + frameThickness / 2, z: 0)
            containerEntity.addChild(topBar)

            // Bottom bar
            let bottomBar = ModelEntity(
                mesh: .generateBox(
                    width: Float(imageSize.width) + frameThickness * 2,
                    height: frameThickness,
                    depth: frameDepth
                ),
                materials: [SimpleMaterial(color: frameColor, isMetallic: true)]
            )
            bottomBar.position = SIMD3(x: 0, y: -Float(imageSize.height / 2) - frameThickness / 2, z: 0)
            containerEntity.addChild(bottomBar)

            // Left bar
            let leftBar = ModelEntity(
                mesh: .generateBox(
                    width: frameThickness,
                    height: Float(imageSize.height),
                    depth: frameDepth
                ),
                materials: [SimpleMaterial(color: frameColor, isMetallic: true)]
            )
            leftBar.position = SIMD3(x: -Float(imageSize.width / 2) - frameThickness / 2, y: 0, z: 0)
            containerEntity.addChild(leftBar)

            // Right bar
            let rightBar = ModelEntity(
                mesh: .generateBox(
                    width: frameThickness,
                    height: Float(imageSize.height),
                    depth: frameDepth
                ),
                materials: [SimpleMaterial(color: frameColor, isMetallic: true)]
            )
            rightBar.position = SIMD3(x: Float(imageSize.width / 2) + frameThickness / 2, y: 0, z: 0)
            containerEntity.addChild(rightBar)

            return containerEntity
        }

        private func animateParticle(_ entity: ModelEntity, delay: Double) {
            // Create floating animation
            let startY = entity.position.y
            let endY = startY + 0.2

            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                var transform = entity.transform
                transform.translation.y = endY

                entity.move(
                    to: transform,
                    relativeTo: entity.parent,
                    duration: 2.0,
                    timingFunction: .easeInOut
                )

                // Repeat animation
                Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
                    var newTransform = entity.transform
                    newTransform.translation.y = entity.position.y > startY + 0.1 ? startY : endY

                    entity.move(
                        to: newTransform,
                        relativeTo: entity.parent,
                        duration: 2.0,
                        timingFunction: .easeInOut
                    )
                }
            }
        }
    }
}

// Extension for UIColor convenience
extension UIColor {
    static var systemGold: UIColor {
        return UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
    }
}
