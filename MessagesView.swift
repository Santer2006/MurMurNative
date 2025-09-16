import SwiftUI

struct MessageItem: Identifiable, Equatable {
    let id = UUID()
    let number: String
    let preview: String
    let date: String
}

struct MessagesView: View {
    @State private var items: [MessageItem] = [
        .init(number: "+7 999 123-45-67", preview: "Привет! Как дела?", date: "15 сент. 2025, 20:40"),
        .init(number: "+7 901 234-56-78", preview: "Отправил файл 📎", date: "15 сент. 2025, 19:15")
    ]
    
    @State private var selectedNumber: String? = nil
    @State private var showDialog = false
    @State private var showingContacts = false

    var body: some View {
        MurMurScreen(title: "Сообщения", showAddButton: true, onAdd: {
            showingContacts = true
        }) {
            List {
                ForEach(items) { item in
                    Button {
                        selectedNumber = item.number
                        showDialog = true
                    } label: {
                        HStack {
                            Image(systemName: "message.fill")
                                .foregroundColor(.green)
                                .font(.system(size: 18))
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.number)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Text(item.preview)
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                Text(item.date)
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                            }
                            
                            Spacer()
                        }
                    }
                    .buttonStyle(.plain)
                    .listRowBackground(Color.clear)
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            if let idx = items.firstIndex(of: item) {
                                items.remove(at: idx)
                            }
                        } label: {
                            Label("Удалить", systemImage: "trash")
                        }
                    }
                }
                
                Text("Смахни влево, чтобы удалить")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .listRowBackground(Color.clear)
            }
            .listStyle(.plain)
            .background(Color.clear)
        }
        .confirmationDialog("Выберите действие", isPresented: $showDialog, titleVisibility: .visible) {
            if let number = selectedNumber {
                Button("Позвонить 📞") {
                    NotificationCenter.default.post(name: .startCallRequested, object: nil, userInfo: ["number": number])
                }
                Button("Написать 💬") {
                    NotificationCenter.default.post(name: .composeMessageRequested, object: nil, userInfo: ["number": number])
                }
            }
            Button("Отмена", role: .cancel) {}
        }
        .fullScreenCover(isPresented: $showingContacts) {
            ContactsPickerView(onSelect: { number in
                NotificationCenter.default.post(name: .composeMessageRequested, object: nil, userInfo: ["number": number])
                showingContacts = false
            })
        }
    }
}
