import SwiftUI

struct DialerView: View {
    @State private var number: String = ""
    @State private var isRegistered: Bool = true   // тестовый индикатор

    var body: some View {
        MurMurScreen(title: "Набор номера", showAddButton: false) {
            VStack(spacing: 16) {
                
                // Набранный номер
                Text(number.isEmpty ? "Введите номер" : number)
                    .font(.title)
                    .foregroundColor(.white)
                    .padding()

                // Цифровая клавиатура
                VStack(spacing: 12) {
                    ForEach([["1","2","3"], ["4","5","6"], ["7","8","9"], ["*","0","#"]], id: \.self) { row in
                        HStack(spacing: 24) {
                            ForEach(row, id: \.self) { key in
                                Button {
                                    number.append(key)
                                } label: {
                                    Text(key)
                                        .font(.title)
                                        .frame(width: 60, height: 60)
                                        .background(Color.white.opacity(0.1))
                                        .foregroundColor(.white)
                                        .clipShape(Circle())
                                }
                            }
                        }
                    }
                }

                // Кнопки управления
                HStack(spacing: 40) {
                    // ⌫ Удалить цифру
                    Button {
                        if !number.isEmpty { number.removeLast() }
                    } label: {
                        Image(systemName: "delete.left")
                            .font(.title2)
                            .foregroundColor(.red)
                    }

                    // 📞 Вызов
                    Button {
                        startCall()
                    } label: {
                        Image(systemName: "phone.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .frame(width: 70, height: 70)
                            .background(Color.green)
                            .clipShape(Circle())
                            .shadow(radius: 5)
                    }

                    // 🗑 Очистить всё
                    Button {
                        number = ""
                    } label: {
                        Image(systemName: "trash")
                            .font(.title2)
                            .foregroundColor(.gray)
                    }
                }
                .padding(.top, 20)

                Spacer()
            }
        }
        // Приём номера из Истории/Контактов
        .onReceive(NotificationCenter.default.publisher(for: .startCallRequested)) { note in
            if let num = note.userInfo?["number"] as? String {
                number = num
                startCall()
            }
        }
    }

    private func startCall() {
        guard !number.isEmpty else { return }
        print("📞 Звонок на номер: \(number)")
        // здесь будет SIP-вызов
    }
}
