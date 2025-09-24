//
//  UploadVideoView.swift
//  maronApp
//
//  Created by Maron Oparison on 5/31/25.
//

import SwiftUI
import PhotosUI
import FirebaseStorage

struct UploadVideoView: View {
    @State private var showVideoPicker = false
    @State private var uploadMessage = ""

    var body: some View {
        VStack(spacing: 20) {
            Button("Select Video to Upload") {
                showVideoPicker = true
            }
            .sheet(isPresented: $showVideoPicker) {
                VideoPicker { videoURL in
                    uploadVideoToFirebase(videoURL)
                }
            }

            if !uploadMessage.isEmpty {
                Text(uploadMessage)
                    .foregroundColor(.green)
            }
        }
        .padding()
    }

    func uploadVideoToFirebase(_ videoURL: URL) {
        let storageRef = Storage.storage().reference().child("videos/\(UUID().uuidString).mov")
        storageRef.putFile(from: videoURL, metadata: nil) { metadata, error in
            if let error = error {
                print("Error uploading video: \(error.localizedDescription)")
                uploadMessage = "Upload failed: \(error.localizedDescription)"
            } else {
                print("Video uploaded successfully!")
                uploadMessage = "Video uploaded successfully!"
            }
        }
    }
}

struct VideoPicker: UIViewControllerRepresentable {
    @Environment(\.presentationMode) var presentationMode
    var onVideoPicked: (URL) -> Void

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.filter = .videos
        config.selectionLimit = 1

        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: VideoPicker

        init(_ parent: VideoPicker) {
            self.parent = parent
        }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            parent.presentationMode.wrappedValue.dismiss()
            guard let result = results.first else { return }

            result.itemProvider.loadFileRepresentation(forTypeIdentifier: "public.movie") { (url, error) in
                if let url = url {
                    // Copy file to a temp location with error handling
                    let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(url.lastPathComponent)
                    do {
                        try FileManager.default.copyItem(at: url, to: tempURL)
                        DispatchQueue.main.async {
                            self.parent.onVideoPicked(tempURL)
                        }
                    } catch {
                        print("Error copying video file: \(error.localizedDescription)")
                    }
                } else if let error = error {
                    print("Error loading video: \(error.localizedDescription)")
                }
            }
        }
    }
}
