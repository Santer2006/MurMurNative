import SwiftUI

struct Contact: Identifiable {
    let id = UUID()
    let name: String
    let phone: String
}

struct ContactsView: View {
    @State private var contacts: [Contact] = [
        Contact(name: "Александр", phone: "+7 999 123-45-67"),
        Contact(name: "Мария", phone: "+7 901 234-56-78"),
        Contact(name: "Иван", phone: "+7 495 765-43-21")
    ]

    var body: some View {
        NavigationStack {
            List {
                ForEach(contacts) { contact in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(contact.name)
                                .foregroundColor(.white)
                                .font(.headline)
                                .fontWeight(.semibold)

                            Text(contact.phone)
                                .foregroundColor(.white.opacity(0.85))
                                .font(.subheadline)
                        }

                        Spacer()

                        // ✅ Рабочая зелёная кнопка звонка
                        Button {
                            call(contact)
                        } label: {
                            Image(systemName: "phone.fill")
                                .foregroundColor(.white)
                                .font(.system(size: 20, weight: .bold))
                                .padding(14)
                                .background(Color.green)
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)     // не даём системе «заглушить» тап
                        .zIndex(1)               // поверх фона карточки
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.orange)
                            .shadow(color: .black.opacity(0.25), radius: 6, x: 0, y: 3)
                    )
                    .contentShape(Rectangle())  // фон не перехватывает тап у кнопки
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .swipeActions {
                        Button(role: .destructive) {
                            delete(contact)
                        } label: {
                            Text("Удалить")
                        }
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden) // убираем белый фон списка
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.90, green: 0.55, blue: 0.00),
                        Color(red: 0.40, green: 0.20, blue: 0.00)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            )
            .navigationTitle("")           // скрываем системное "Контакты"
            .navigationBarHidden(true)     // убираем бар iOS
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Контакты")
                        .font(.headline)
                        .foregroundColor(.white)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: — Логика
    private func call(_ contact: Contact) {
        // сюда подключится ваш SIP/Call-код
        print("📞 Звоним: \(contact.phone)")
    }

    private func delete(_ contact: Contact) {
        contacts.removeAll { $0.id == contact.id }
    }
}
