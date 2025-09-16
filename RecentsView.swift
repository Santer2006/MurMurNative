import SwiftUI

struct RecentItem: Identifiable, Equatable {
    let id = UUID()
    let number: String
    let subtitle: String
    let kind: Kind

    enum Kind {
        case outgoing, incoming, missed
    }
}

struct RecentsView: View {
    @State private var items: [RecentItem] = [
        .init(number: "+7 999 123-45-67", subtitle: "Исходящий • 15 сент. 2025, 20:55", kind: .outgoing),
        .init(number: "+7 901 234-56-78", subtitle: "Входящий • 15 сент. 2025, 18:20", kind: .incoming),
        .init(number: "+7 495 765-43-21", subtitle: "Пропущенный • 15 сент. 2025, 11:03", kind: .missed)
    ]
    
    @State private var selectedNumber: String? = nil
    @State private var showDialog = false   // состояние для диалога

    var body: some View {
        MurMurScreen(title: "История", showAddButton: false) {
            List {
                ForEach(items) { item in
                    Button {
                        // 👉 при тапе на строку сохраняем номер и показываем выбор
                        selectedNumber = item.number
                        showDialog = true
                    } label: {
                        HStack {
                            Image(systemName: iconName(for: item.kind))
                                .foregroundColor(color(for: item.kind))
                                .font(.system(size: 16, weight: .semibold))

                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.number)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Text(item.subtitle)
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }

                            Spacer()
                        }
                    }
                    .buttonStyle(.plain)
                    .listRowBackground(Color.clear)
                    // свайп для удаления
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

                // 👉 Текст внизу списка
                Text("Смахни влево, чтобы удалить")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .listRowBackground(Color.clear)
            }
            .listStyle(.plain)
            .background(Color.clear)
        }
        // 👇 Диалог выбора действия
        .confirmationDialog("Выберите действие", isPresented: $showDialog, titleVisibility: .visible) {
            if let number = selectedNumber {
                Button("Позвонить 📞") {
                    NotificationCenter.default.post(
                        name: .startCallRequested,
                        object: nil,
                        userInfo: ["number": number]
                    )
                }
                Button("Написать 💬") {
                    NotificationCenter.default.post(
                        name: .composeMessageRequested,
                        object: nil,
                        userInfo: ["number": number]
                    )
                }
            }
            Button("Отмена", role: .cancel) {}
        }
    }

    private func iconName(for kind: RecentItem.Kind) -> String {
        switch kind {
        case .outgoing: return "arrow.up.right"
        case .incoming: return "arrow.down.left"
        case .missed:   return "xmark.circle"
        }
    }

    private func color(for kind: RecentItem.Kind) -> Color {
        switch kind {
        case .outgoing: return .green
        case .incoming: return .cyan
        case .missed:   return .red
        }
    }
}
