import SwiftUI

struct ContactsView: View {
    @State private var contacts: [(id: UUID, name: String, number: String)] = [
        (UUID(), "Александр", "+7 999 123-45-67"),
        (UUID(), "Мария",     "+7 901 234-56-78"),
        (UUID(), "Офис",      "+7 495 765-43-21")
    ]

    // 🔎 Поиск
    @State private var searchText = ""

    // Отфильтрованный список (по имени и номеру)
    private var filteredContacts: [(id: UUID, name: String, number: String)] {
        let qRaw = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let q = qRaw.lowercased()
        let qDigits = cleanDigits(qRaw)

        guard !q.isEmpty else { return contacts }

        return contacts.filter { c in
            let nameMatch = c.name.lowercased().contains(q)
            if !qDigits.isEmpty {
                return nameMatch || cleanDigits(c.number).contains(qDigits)
            } else {
                return nameMatch
            }
        }
    }

    var body: some View {
        ZStack {
            // Фон
            LinearGradient(
                gradient: Gradient(colors: [Color.blue.opacity(0.85), Color.black]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Список + подсказка снизу
            VStack(spacing: 0) {
                List {
                    if filteredContacts.isEmpty {
                        // Пустой результат поиска
                        VStack(spacing: 8) {
                            Image(systemName: "person.crop.circle.badge.questionmark")
                                .font(.system(size: 36, weight: .semibold))
                                .foregroundColor(.white.opacity(0.7))
                            Text("Ничего не найдено")
                                .foregroundColor(.white.opacity(0.9))
                            if !searchText.isEmpty {
                                Text("Измените запрос поиска")
                                    .font(.footnote)
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    } else {
                        ForEach(filteredContacts, id: \.id) { contact in
                            HStack(spacing: 12) {
                                // Аватар-заглушка с инициалами
                                ZStack {
                                    Circle()
                                        .fill(Color.white.opacity(0.15))
                                        .frame(width: 36, height: 36)
                                    Text(initials(from: contact.name))
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.white)
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(contact.name)
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.white)
                                    Text(contact.number)
                                        .font(.system(size: 14))
                                        .foregroundColor(.white.opacity(0.7))
                                }

                                Spacer()

                                // Быстрый вызов по тапу на иконку
                                Button {
                                    startCall(contact.number)
                                } label: {
                                    Image(systemName: "phone.fill")
                                        .foregroundColor(.green)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.vertical, 6)
                            .listRowBackground(Color.clear)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                // Тап по строке — тоже звонок (если хочешь, можно сделать переход в карточку)
                                startCall(contact.number)
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    if let idx = contacts.firstIndex(where: { $0.id == contact.id }) {
                                        contacts.remove(at: idx)
                                    }
                                } label: { Text("Удалить") }
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                // 🔎 Поле поиска в навбаре
                .searchable(
                    text: $searchText,
                    placement: .navigationBarDrawer(displayMode: .always),
                    prompt: "Поиск контактов"
                )

                // Подсказка внизу
                Text("Смахните влево по контакту, чтобы удалить")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.6))
                    .padding(.vertical, 6)
            }
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Контакты")
                    .font(.headline)
                    .foregroundColor(.white)
            }
        }
    }

    // MARK: - Helpers

    private func initials(from name: String) -> String {
        let parts = name.split(separator: " ")
        let first = parts.first?.first.map(String.init) ?? ""
        let second = parts.dropFirst().first?.first.map(String.init) ?? ""
        return (first + second).uppercased()
    }

    private func cleanDigits(_ s: String) -> String {
        // Оставляем только + и цифры — удобнее искать по номеру
        s.filter { "+0123456789".contains($0) }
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
