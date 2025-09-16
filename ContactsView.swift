import SwiftUI

struct ContactsView: View {
    struct ContactItem: Identifiable, Equatable {
        let id = UUID()
        let name: String
        let number: String
    }

    @State private var items: [ContactItem] = [
        .init(name: "Александр", number: "+7 999 123-45-67"),
        .init(name: "Мария",    number: "+7 901 234-56-78"),
        .init(name: "Иван",     number: "+7 495 765-43-21")
    ]

    @State private var selectedNumber: String? = nil
    @State private var showDialog = false
    @State private var showingAddContact = false   // для кнопки ➕

    var body: some View {
        MurMurScreen(title: "Контакты", showAddButton: true, onAdd: {
            showingAddContact = true
        }) {
            List {
                ForEach(items) { item in
                    Button {
                        selectedNumber = item.number
                        showDialog = true
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.name)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Text(item.number)
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }
                            Spacer()
                        }
                    }
                    .buttonStyle(.plain)
                    .listRowBackground(Color.clear)
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            if let idx = items.firstIndex(of: item) { items.remove(at: idx) }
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
            .scrollContentBackground(.hidden)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 18/255, green: 0/255,  blue: 70/255),
                        Color(red: 36/255, green: 0/255,  blue: 100/255),
                        Color(red: 60/255, green: 0/255,  blue: 120/255)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
        .confirmationDialog("Выберите действие", isPresented: $showDialog, titleVisibility: .visible) {
            if let number = selectedNumber {
                Button("Позвонить 📞") {
                    NotificationCenter.default.post(
                        name: .startCallRequested, object: nil,
                        userInfo: ["number": number]
                    )
                }
                Button("Написать 💬") {
                    NotificationCenter.default.post(
                        name: .composeMessageRequested, object: nil,
                        userInfo: ["number": number]
                    )
                }
            }
            Button("Отмена", role: .cancel) {}
        }
        // ⬇️ ПОДКЛЮЧАЕМ ИМЕННО НОВЫЙ ЭКРАН
        .sheet(isPresented: $showingAddContact) {
            NewContactView { name, number in
                items.append(.init(name: name, number: number))
                showingAddContact = false
            }
        }
    }
}
