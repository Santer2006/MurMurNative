import SwiftUI

struct ContactsPickerView: View {
    @Environment(\.dismiss) private var dismiss
    let onSelect: (String) -> Void

    @State private var searchText = ""

    // тестовые контакты (позже заменим на реальные)
    private let contacts: [ContactItem] = [
        .init(name: "Александр", number: "+7 999 123-45-67"),
        .init(name: "Мария",     number: "+7 901 234-56-78"),
        .init(name: "Иван",      number: "+7 495 765-43-21")
    ]

    // единый фиолетовый фон
    private let murmurGradient = LinearGradient(
        colors: [
            Color(red: 28/255, green: 0/255, blue: 70/255),
            Color(red: 58/255, green: 0/255, blue: 120/255)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // фильтрация по поиску
    private var filteredContacts: [ContactItem] {
        if searchText.isEmpty { return contacts }
        return contacts.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.number.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationView {
            List(filteredContacts) { item in
                Button {
                    onSelect(item.number)   // вернуть выбранный номер
                    dismiss()
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.name)
                            .font(.headline)
                            .foregroundColor(.white)
                        Text(item.number)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                }
                .buttonStyle(.plain)
                .listRowBackground(Color.clear)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(murmurGradient.ignoresSafeArea())
            .searchable(text: $searchText, prompt: "Поиск контакта") // 🔎 поиск
            .navigationTitle("Выбор контакта")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // ← активная стрелка назад
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .font(.title3)
                            .foregroundColor(.white)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

// модель контакта
struct ContactItem: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let number: String
}
