import SwiftUI

struct MessagesView: View {
    @State private var chats = [
        (id: UUID(), number: "+7 999 123-45-67", last: "Привет! Как дела?", unread: true),
        (id: UUID(), number: "+7 901 234-56-78", last: "Звони позже, я занят.", unread: false),
        (id: UUID(), number: "+7 495 765-43-21", last: "Ок, жду.", unread: true)
    ]

    var body: some View {
        ZStack {
            // Фон
            LinearGradient(
                gradient: Gradient(colors: [Color.green.opacity(0.9), Color.black]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Список + подсказка снизу
            VStack(spacing: 0) {
                List {
                    ForEach(chats, id: \.id) { chat in
                        NavigationLink(destination: ChatView(contact: chat.number)) {
                            HStack {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(chat.number)
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(.white)

                                    Text(chat.last)
                                        .font(.system(size: 15))
                                        .foregroundColor(chat.unread ? .yellow : .white.opacity(0.7))
                                }
                                Spacer()
                                if chat.unread {
                                    Circle()
                                        .fill(Color.blue)
                                        .frame(width: 10, height: 10)
                                }
                            }
                            .padding(.vertical, 6)
                        }
                        .listRowBackground(Color.clear)
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                if let idx = chats.firstIndex(where: { $0.id == chat.id }) {
                                    chats.remove(at: idx)
                                }
                            } label: {
                                Text("Удалить")
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)

                // Подсказка внизу
                Text("Смахните влево по чату, чтобы удалить")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.6))
                    .padding(.vertical, 6)
            }
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Сообщения")
                    .font(.headline)
                    .foregroundColor(.white)
            }
        }
    }
}

#Preview {
    NavigationStack {
        MessagesView()
    }
}
