//
//  AddPostView.swift
//  Trip Verse
//
//  Created by Melissa Ywahashi on 2025/07/23.
//

import SwiftUI
import PhotosUI

struct AddPostView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var tripData: TripData

    @State private var image: UIImage?
    @State private var caption = ""
    @State private var showingPicker = false

    var isFormValid: Bool {
        image != nil && !caption.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Foto")) {
                    Button(action: { showingPicker = true }) {
                        if let img = image {
                            Image(uiImage: img)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 200)
                                .cornerRadius(8)
                        } else {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(style: StrokeStyle(lineWidth: 2, dash: [5]))
                                    .frame(height: 200)
                                Text("Toque para escolher imagem")
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                }

                Section(header: Text("Legenda")) {
                    TextField("Insira uma legenda", text: $caption)
                        .disableAutocorrection(true)
                        .accessibilityLabel("Legenda do post")
                }
            }
            .navigationTitle("Novo Post")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        guard let img = image,
                              let data = img.jpegData(compressionQuality: 0.8) else {
                            // Simplesmente saia do bloco
                            return
                        }
                        let newPost = Post(imageData: data, caption: caption)
                        tripData.addPost(newPost)
                        dismiss()
                    }
                    .accessibilityLabel("Salvar novo post")
                    .disabled(!isFormValid)
                }
            }
            .sheet(isPresented: $showingPicker) {
                PHPickerViewController.View(image: $image)
            }
        }
    }
}

// Helper to present PHPicker in SwiftUI
extension PHPickerViewController {
    struct View: UIViewControllerRepresentable {
        @Binding var image: UIImage?

        func makeUIViewController(context: Context) -> PHPickerViewController {
            var config = PHPickerConfiguration()
            config.filter = .images
            let picker = PHPickerViewController(configuration: config)
            picker.delegate = context.coordinator
            return picker
        }

        func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

        func makeCoordinator() -> Coordinator { Coordinator(self) }

        class Coordinator: NSObject, PHPickerViewControllerDelegate {
            let parent: View
            init(_ parent: View) { self.parent = parent }
            func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
                picker.dismiss(animated: true)
                guard let provider = results.first?.itemProvider,
                      provider.canLoadObject(ofClass: UIImage.self) else { return }
                provider.loadObject(ofClass: UIImage.self) { object, _ in
                    DispatchQueue.main.async {
                        self.parent.image = object as? UIImage
                    }
                }
            }
        }
    }
}

#Preview {
    AddPostView()
        .environmentObject(TripData())
}
