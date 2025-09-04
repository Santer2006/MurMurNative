import SwiftUI

struct RecentsView: View {
    @ObservedObject private var store = CallHistoryStore.shared
    @Environment(\.openURL) private var openURL

    var body: some View {
        ZStack {
            // Фон
            LinearGradient(
                gradient: Gradient(colors: [Color.purple, Color.black]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Список
            List {
                if store.calls.isEmpty {
                    // Пустое состояние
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
                            // Иконка типа
                            icon(for: call.type)
                                .frame(width: 22)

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

                            // Длительность
                            if call.duration > 0 {
                                Text(durationText(call.duration))
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.7))
                            }
                        }
                        .padding(.vertical, 6)
                        .listRowBackground(Color.clear)
                        .contentShape(Rectangle()) // тап по всей строке
                        .onTapGesture {
                            startCall(call.contact)  // ← ТАП = инициировать вызов
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                store.delete(call)
                            } label: {
                                Text("Удалить")
                            }
                        }
                    }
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

    private func startCall(_ contact: String) {
        // нормализуем номер до цифр и +
        let digits = contact.filter { "+0123456789".contains($0) }

        // Отправляем событие внутри приложения (для SIP DialerView)
        NotificationCenter.default.post(
            name: .startCallRequested,
            object: nil,
            userInfo: ["number": digits]
        )

        // Если захочешь быстрый системный вызов вместо SIP, раскомментируй:
        // if let url = URL(string: "tel://\(digits)") { openURL(url) }
    }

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
}

// MARK: - Notification name
extension Notification.Name {
    static let startCallRequested = Notification.Name("StartCallRequested")
}
