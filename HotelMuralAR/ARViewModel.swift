//
//  ARViewModel.swift
//  HotelMuralAR
//
//  View model for managing AR state and photo capture
//

import SwiftUI
import RealityKit
import ARKit

class ARViewModel: ObservableObject {
    @Published var isTracking = false
    var arView: ARView?

    func capturePhoto(completion: @escaping (UIImage?) -> Void) {
        guard let arView = arView else {
            completion(nil)
            return
        }

        // Capture snapshot
        arView.snapshot(saveToHDR: false) { image in
            completion(image)
        }
    }

    func resetTracking() {
        guard let arView = arView else { return }

        let configuration = ARImageTrackingConfiguration()

        if let referenceImages = ARReferenceImage.referenceImages(
            inGroupNamed: "MuralImages",
            bundle: nil
        ) {
            configuration.trackingImages = referenceImages
            configuration.maximumNumberOfTrackedImages = 3
        }

        arView.session.run(configuration, options: [.resetTracking, .removeExistingAnchors])
    }
}
