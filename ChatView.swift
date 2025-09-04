import SwiftUI
import PhotosUI
import UniformTypeIdentifiers
import QuickLook

// MARK: — Модель для предпросмотра (Identifiable)
struct PreviewItem: Identifiable {
    let id = UUID()
    let url: URL
}

struct ChatView: View {
    let contact: String

    // MARK: — Модель сообщений
    struct ChatItem: Identifiable, Equatable {
        enum Kind: Equatable {
            case text(String)
            case image(UIImage)
            case file(name: String, url: URL)
        }
        let id = UUID()
        var kind: Kind

        static func == (lhs: ChatItem, rhs: ChatItem) -> Bool {
            lhs.id == rhs.id
        }
    }

    // MARK: — Состояния
    @State private var message: String = ""
    @State private var messages: [ChatItem] = [
        .init(kind: .text("Привет!")),
        .init(kind: .text("Как дела?"))
    ]

    @State private var showAttachMenu = false
    @State private var showPhotoPicker = false
    @State private var selectedPhotoItems: [PhotosPickerItem] = []
    @State private var showDocPicker = false
    @State private var pickedDocumentURLs: [URL] = []
    @State private var quickLookItem: PreviewItem?   // ✅ заменили URL? на PreviewItem?

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color.green.opacity(0.9), Color.black]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(messages) { item in
                            HStack {
                                Spacer()
                                bubble(for: item)
                                    .onLongPressGesture {
                                        if let idx = messages.firstIndex(of: item) {
                                            messages.remove(at: idx)
                                        }
                                    }
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.top, 8)
                }

                HStack(spacing: 10) {
                    Button {
                        showAttachMenu = true
                    } label: {
                        Image(systemName: "paperclip")
                            .font(.system(size: 18, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .confirmationDialog("Вложение", isPresented: $showAttachMenu, titleVisibility: .visible) {
                        Button("Фото из галереи") { showPhotoPicker = true }
                        Button("Файл") { showDocPicker = true }
                        Button("Отмена", role: .cancel) { }
                    }

                    TextField("Сообщение...", text: $message)
                        .textFieldStyle(.roundedBorder)

                    Button("Отправить") {
                        let text = message.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !text.isEmpty else { return }
                        messages.append(.init(kind: .text(text)))
                        message = ""
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
            }
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(contact)
                    .font(.headline)
                    .foregroundColor(.white)
            }
        }
        .photosPicker(isPresented: $showPhotoPicker,
                      selection: $selectedPhotoItems,
                      maxSelectionCount: 10,
                      matching: .images)
        .onChange(of: selectedPhotoItems) { _, newItems in
            guard !newItems.isEmpty else { return }
            Task {
                for item in newItems {
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        messages.append(.init(kind: .image(image)))
                    }
                }
                selectedPhotoItems.removeAll()
            }
        }
        .sheet(isPresented: $showDocPicker) {
            DocumentPicker(allowMultiple: true) { urls in
                guard let urls, !urls.isEmpty else { return }
                for url in urls {
                    messages.append(.init(kind: .file(name: url.lastPathComponent, url: url)))
                }
            }
        }
        // ✅ исправлено: используем quickLookItem
        .sheet(item: $quickLookItem) { item in
            QuickLookPreview(url: item.url)
                .ignoresSafeArea()
        }
    }

    // MARK: — UI для пузырей
    @ViewBuilder
    private func bubble(for item: ChatItem) -> some View {
        switch item.kind {
        case .text(let t):
            Text(t)
                .padding(.vertical, 10)
                .padding(.horizontal, 14)
                .background(Color.black.opacity(0.25))
                .foregroundColor(.white)
                .cornerRadius(12)

        case .image(let img):
            Image(uiImage: img)
                .resizable()
                .scaledToFill()
                .frame(width: 180, height: 180)
                .clipped()
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.15), lineWidth: 0.5))
                .shadow(radius: 3, y: 1)

        case .file(let name, let url):
            HStack(spacing: 10) {
                Image(systemName: "doc.fill")
                    .font(.system(size: 18, weight: .semibold))
                Text(name)
                    .lineLimit(1)
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 14)
            .background(Color.black.opacity(0.25))
            .foregroundColor(.white)
            .cornerRadius(12)
            .onTapGesture {
                quickLookItem = PreviewItem(url: url)   // ✅ фикс
            }
        }
    }
} // конец ChatView

// MARK: — DocumentPicker
struct DocumentPicker: UIViewControllerRepresentable {
    var allowMultiple: Bool
    var onPick: ([URL]?) -> Void

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let types: [UTType] = [.item]
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: true)
        picker.delegate = context.coordinator
        picker.allowsMultipleSelection = allowMultiple
        return picker
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }

    final class Coordinator: NSObject, UIDocumentPickerDelegate {
        let onPick: ([URL]?) -> Void
        init(onPick: @escaping ([URL]?) -> Void) { self.onPick = onPick }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            onPick(urls)
        }
        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            onPick(nil)
        }
    }
}

// MARK: — QuickLookPreview
struct QuickLookPreview: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> QLPreviewController {
        let c = QLPreviewController()
        c.dataSource = context.coordinator
        return c
    }

    func updateUIViewController(_ controller: QLPreviewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(url: url) }

    final class Coordinator: NSObject, QLPreviewControllerDataSource {
        let url: URL
        init(url: URL) { self.url = url }

        func numberOfPreviewItems(in controller: QLPreviewController) -> Int { 1 }
        func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
            url as NSURL
        }
    }
}

#Preview {
    ChatView(contact: "+7 999 123-45-67")
}
