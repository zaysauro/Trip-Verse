import SwiftUI

struct PhotoPost: Identifiable, Equatable {
    let id: UUID
    let image: UIImage
    let caption: String
}

class PhotoFeedData: ObservableObject {
    @Published var posts: [PhotoPost] = []
}

struct PhotoFeedView: View {
    @StateObject private var feedData = PhotoFeedData()
    @State private var showingImagePicker = false
    @State private var newImage: UIImage?
    @State private var newCaption = ""

    // Cálculo do tamanho de cada célula do grid
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        NavigationView {
            ZStack {
                if feedData.posts.isEmpty {
                    VStack {
                        Spacer()
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 70))
                            .foregroundColor(.secondary)
                        Text("Nenhuma foto postada ainda.")
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                    .background(LinearGradient(gradient: Gradient(colors: [Color(.systemGray6), .white]), startPoint: .top, endPoint: .bottom))
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 2) {
                            ForEach(feedData.posts) { post in
                                VStack(spacing: 0) {
                                    Image(uiImage: post.image)
                                        .resizable()
                                        .aspectRatio(1, contentMode: .fill)
                                        .frame(width: gridCellWidth, height: gridCellWidth)
                                        .clipped()
                                    if !post.caption.isEmpty {
                                        Text(post.caption)
                                            .font(.caption)
                                            .lineLimit(1)
                                            .padding(.horizontal, 2)
                                            .padding(.vertical, 2)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .background(Color(.systemGray6))
                                    }
                                }
                                .cornerRadius(8)
                                .shadow(radius: 1)
                            }
                        }
                        .padding(2)
                        .background(LinearGradient(gradient: Gradient(colors: [Color.white, Color(.systemGray6)]), startPoint: .top, endPoint: .bottom))
                    }
                }

                // Botão flutuante "+"
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: {
                            showingImagePicker = true
                        }) {
                            Image(systemName: "plus")
                                .font(.system(size: 30, weight: .bold))
                                .foregroundColor(.white)
                                .padding()
                                .background(LinearGradient(gradient: Gradient(colors: [.blue, .purple]), startPoint: .top, endPoint: .bottom))
                                .clipShape(Circle())
                                .shadow(radius: 4)
                        }
                        .padding(.trailing, 22)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("Feed")
            .sheet(isPresented: $showingImagePicker, onDismiss: addPhoto) {
                ImagePicker(selectedImage: $newImage)
            }
            .alert("Legenda da Foto", isPresented: Binding(
                get: { newImage != nil },
                set: { if !$0 { newImage = nil } }
            )) {
                TextField("Digite uma legenda curta...", text: $newCaption)
                Button("Salvar", action: savePost)
                Button("Cancelar", role: .cancel) {
                    newImage = nil
                    newCaption = ""
                }
            }
        }
    }

    // Tamanho dinâmico para grid 3x3
    var gridCellWidth: CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        return (screenWidth / 3) - 4 // padding/margem
    }

    // Adiciona nova foto ao feed
    func addPhoto() {
        // Não precisa fazer nada aqui!
    }

    func savePost() {
        if let img = newImage {
            let post = PhotoPost(id: UUID(), image: img, caption: newCaption)
            feedData.posts.insert(post, at: 0)
            newImage = nil
            newCaption = ""
        }
    }
}

// ImagePicker UIKit wrapper
import UIKit
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.allowsEditing = false
        return picker
    }
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker
        init(_ parent: ImagePicker) { self.parent = parent }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
            }
            picker.dismiss(animated: true)
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}

#Preview {
    PhotoFeedView()
}
