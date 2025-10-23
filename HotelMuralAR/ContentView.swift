//
//  ContentView.swift
//  HotelMuralAR
//
//  Main view for the AR experience
//

import SwiftUI

struct ContentView: View {
    @StateObject private var arViewModel = ARViewModel()
    @State private var showingPhotoLibrary = false
    @State private var capturedImage: UIImage?

    var body: some View {
        ZStack {
            // AR View (full screen)
            ARViewContainer(viewModel: arViewModel)
                .edgesIgnoringSafeArea(.all)

            // UI Overlay
            VStack {
                // Top bar with title
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Hotel Mural AR")
                            .font(.title2)
                            .fontWeight(.bold)
                        Text("Point camera at murals")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .foregroundColor(.white)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.ultraThinMaterial)
                    )

                    Spacer()
                }
                .padding()

                Spacer()

                // Bottom controls
                HStack(spacing: 40) {
                    // Gallery button
                    Button(action: {
                        showingPhotoLibrary = true
                    }) {
                        Image(systemName: "photo.on.rectangle")
                            .font(.system(size: 28))
                            .foregroundColor(.white)
                            .frame(width: 60, height: 60)
                            .background(Circle().fill(.ultraThinMaterial))
                    }

                    // Capture button
                    Button(action: {
                        capturePhoto()
                    }) {
                        Circle()
                            .stroke(Color.white, lineWidth: 4)
                            .frame(width: 70, height: 70)
                            .overlay(
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 60, height: 60)
                            )
                    }

                    // Info button
                    Button(action: {
                        // Show info/help
                    }) {
                        Image(systemName: "info.circle")
                            .font(.system(size: 28))
                            .foregroundColor(.white)
                            .frame(width: 60, height: 60)
                            .background(Circle().fill(.ultraThinMaterial))
                    }
                }
                .padding(.bottom, 40)
            }

            // Tracking status indicator
            if arViewModel.isTracking {
                VStack {
                    HStack {
                        Image(systemName: "viewfinder")
                            .foregroundColor(.green)
                        Text("Mural Detected!")
                            .foregroundColor(.white)
                            .fontWeight(.semibold)
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(.green.opacity(0.8))
                    )
                    .padding(.top, 100)

                    Spacer()
                }
            }
        }
        .sheet(isPresented: $showingPhotoLibrary) {
            if let image = capturedImage {
                ImagePreviewView(image: image)
            }
        }
    }

    private func capturePhoto() {
        arViewModel.capturePhoto { image in
            capturedImage = image
            if image != nil {
                showingPhotoLibrary = true
            }
        }
    }
}

struct ImagePreviewView: View {
    let image: UIImage
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            VStack {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)

                HStack(spacing: 20) {
                    Button(action: {
                        shareImage()
                    }) {
                        Label("Share", systemImage: "square.and.arrow.up")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(10)
                    }

                    Button(action: {
                        saveToLibrary()
                    }) {
                        Label("Save", systemImage: "square.and.arrow.down")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.green)
                            .cornerRadius(10)
                    }
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func shareImage() {
        let activityVC = UIActivityViewController(activityItems: [image], applicationActivities: nil)

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }

    private func saveToLibrary() {
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
