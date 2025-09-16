import SwiftUI

struct NewContactView: View {
    @State private var name: String = ""
    @State private var number: String = ""
    @State private var search: String = ""

    let onSave: (String, String) -> Void
    @Environment(\.dismiss) private var dismiss

    // Фиолетовый градиент, как в остальных экранах
    private var murGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 18/255, green: 0/255,  blue: 70/255),
                Color(red: 36/255, green: 0/255,  blue: 100/255),
                Color(red: 60/255, green: 0/255,  blue: 120/255)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var body: some View {
        NavigationView {
            ZStack {
                murGradient.ignoresSafeArea()

                VStack(spacing: 12) {
                    // 🔍 Поиск (поле под твой будущий функционал)
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                        TextField("Поиск контакта...", text: $search)
                            .textInputAutocapitalization(.none)
                            .disableAutocorrection(true)
                    }
                    .padding(10)
                    .background(Color.white.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .foregroundColor(.white)
                    .padding(.horizontal)

                    // Форма ввода
                    Form {
                        Section(header: Text("Имя").foregroundColor(.white.opacity(0.7))) {
                            TextField("Введите имя", text: $name)
                                .foregroundColor(.white)
                                .tint(.white)
                        }
                        Section(header: Text("Номер").foregroundColor(.white.opacity(0.7))) {
                            TextField("Введите номер", text: $number)
                                .keyboardType(.phonePad)
                                .foregroundColor(.white)
                                .tint(.white)
                        }
                    }
                    .scrollContentBackground(.hidden)   // убираем белый фон
                    .background(Color.clear)            // показываем градиент
                }
            }
            .navigationTitle("Новый контакт")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        onSave(name, number)
                        dismiss()
                    }
                    .disabled(name.isEmpty || number.isEmpty)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
