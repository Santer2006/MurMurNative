import SwiftUI

struct RecentsView: View {
    @ObservedObject private var store = CallHistoryStore.shared

    var body: some View {
        ZStack {
            // фон
            LinearGradient(
                gradient: Gradient(colors: [Color.purple, Color.black]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // ⬇️ ВАЖНО: список + подсказка внизу, всё в одном VStack
            VStack(spacing: 0) {
                List {
                    if store.calls.isEmpty {
                        // пустое состояние
                        VStack(spacing: 8) {
                            Image(systemName: "clock.arrow.circlepath")
                                .font(.system(size: 36, weight: .semibold))
                                .foregroundColor(.white.opacity(0.7))
                            Text("История пуста")
                                .foregroundColor(.white.opacity(0.9))
                            Text("Здесь появятся ваши звонки")
                                .font(.footnote)
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    } else {
                        ForEach(store.calls) { call in
                            HStack {
                                icon(for: call.type).frame(width: 22)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(call.contact)
                                        .font(.headline)
                                        .foregroundColor(.white)

                                    HStack(spacing: 8) {
                                        Text(typeText(call.type))
                                        Text("•")
                                        Text(dateText(call.date))
                                    }
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.65))
                                    .lineLimit(1)
                                }

                                Spacer()

                                if call.duration > 0 {
                                    Text(durationText(call.duration))
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.7))
                                }
                            }
                            .padding(.vertical, 6)
                            .listRowBackground(Color.clear)
                            .contentShape(Rectangle())                 // тап по всей строке
                            .onTapGesture { startCall(call.contact) }  // тап → звонок
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) { store.delete(call) } label: { Text("Удалить") }
                            }
                        }
                        // поддержка onDelete (режим редактирования)
                        .onDelete { indexSet in
                            indexSet.forEach { idx in
                                let call = store.calls[idx]
                                store.delete(call)
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                .listStyle(.insetGrouped)
                .listRowSeparator(.visible)
                .listRowSeparatorTint(.white.opacity(0.15))

                // 🔽 Подсказка снизу — мелко и ненавязчиво
                Text("Смахните влево по записи, чтобы удалить")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.6))
                    .padding(.vertical, 6)
                    .padding(.bottom, 2)
            }
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("История")
                    .font(.headline)
                    .foregroundColor(.white)
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                if !store.calls.isEmpty {
                    Button("Очистить") { store.clear() }
                        .foregroundColor(.white)
                }
            }
        }
    }

    // MARK: - Helpers

    private func typeText(_ type: RecentCall.CallType) -> String {
        switch type {
        case .outgoing: return "Исходящий"
        case .incoming: return "Входящий"
        case .missed:   return "Пропущенный"
        }
    }

    private func icon(for type: RecentCall.CallType) -> some View {
        switch type {
        case .outgoing:
            return Image(systemName: "arrow.up.right")
                .foregroundColor(.green)
        case .incoming:
            return Image(systemName: "arrow.down.left")
                .foregroundColor(.blue)
        case .missed:
            return Image(systemName: "xmark.circle.fill")
                .foregroundColor(.red)
        }
    }

    private func dateText(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "ru_RU")
        fmt.dateStyle = .medium
        fmt.timeStyle = .short
        return fmt.string(from: date)
    }

    private func durationText(_ seconds: TimeInterval) -> String {
        let s = Int(seconds)
        let m = s / 60
        let r = s % 60
        return String(format: "%d:%02d", m, r)
    }

    private func startCall(_ contact: String) {
        let digits = contact.filter { "+0123456789".contains($0) }
        NotificationCenter.default.post(
            name: .startCallRequested,
            object: nil,
            userInfo: ["number": digits]
        )
    }
}

extension Notification.Name {
    static let startCallRequested = Notification.Name("StartCallRequested")
}
