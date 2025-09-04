import SwiftUI
import UIKit

struct DialerView: View {
    @State private var number: String = ""

    // Алерт для симулятора/ошибок системного вызова
    @State private var showCallAlert = false
    @State private var alertMessage = ""

    // === ТОНКАЯ НАСТРОЙКА ===
    private let keypadTopOffset: CGFloat = 88   // ≈ 2 см
    private let keySize: CGFloat = 76
    private let keyCorner: CGFloat = 22
    private let keySpacing: CGFloat = 16
    private let gridPadding: CGFloat = 22
    private let smallRoundSize: CGFloat = 56
    private let bigRoundSize: CGFloat = 86
    // ========================

    // Сетка 3 колонки
    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: keySpacing), count: 3)
    }

    var body: some View {
        ZStack {
            // Фон «айфон»-стиль
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.10, green: 0.50, blue: 0.90),
                    Color(red: 0.03, green: 0.19, blue: 0.45)
                ]),
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Заголовок по центру
                Text(number.isEmpty ? "Введите номер" : number)
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                    .padding(.top, 18)
                    .padding(.horizontal, 22)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)

                // Сдвиг клавиатуры вниз (~2 см)
                Spacer().frame(height: keypadTopOffset)

                // === КЛАВИАТУРА 3×4 ===
                LazyVGrid(columns: columns, spacing: keySpacing) {
                    key("1") { append("1") }
                    key("2") { append("2") }
                    key("3") { append("3") }

                    key("4") { append("4") }
                    key("5") { append("5") }
                    key("6") { append("6") }

                    key("7") { append("7") }
                    key("8") { append("8") }
                    key("9") { append("9") }

                    key("*") { append("*") }
                    key("0") { append("0") }
                        .onLongPressGesture(minimumDuration: 0.35) { append("+") }
                    key("#") { append("#") }
                }
                .padding(.horizontal, gridPadding)
                // === КОНЕЦ КЛАВИАТУРЫ ===

                // Нижний ряд кнопок
                HStack(spacing: 36) {
                    roundSmall("delete.left") {
                        if !number.isEmpty { number.removeLast() }
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    }
                    roundCall {
                        startCall()
                    }
                    roundSmall("xmark") {
                        number.removeAll()
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    }
                }
                .padding(.top, 12)

                Spacer(minLength: 12)
            }
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Набор")
                    .font(.headline)
                    .foregroundColor(.white)
            }
        }
        // Приём номера из «Истории»
        .onReceive(NotificationCenter.default.publisher(for: .startCallRequested)) { note in
            if let num = note.userInfo?["number"] as? String {
                number = num
                startCall()
            }
        }
        // Алерт для симулятора/ошибок системного вызова
        .alert("Звонок", isPresented: $showCallAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - Плитка цифры (стеклянная, финальный вариант)
    private func key(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack {
                let shape = RoundedRectangle(cornerRadius: keyCorner, style: .continuous)

                shape
                    .fill(Color.white.opacity(0.13))
                    .overlay(
                        LinearGradient(
                            colors: [Color.white.opacity(0.38), Color.white.opacity(0.10), .clear],
                            startPoint: .topLeading, endPoint: .center
                        )
                        .clipShape(shape)
                    )
                    .overlay(
                        shape.stroke(Color.white.opacity(0.18), lineWidth: 0.8)
                    )
                    .overlay(
                        shape
                            .stroke(Color.black.opacity(0.08), lineWidth: 1)
                            .blur(radius: 1.2)
                            .clipShape(shape)
                            .opacity(0.6)
                    )
                    .shadow(color: .black.opacity(0.22), radius: 8, y: 3)
                    .frame(height: keySize)

                Text(title)
                    .font(.system(size: 27, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
        .buttonStyle(.plain)
        .contentShape(RoundedRectangle(cornerRadius: keyCorner, style: .continuous))
    }

    // MARK: - Малые круглые (контрастнее и «стекляннее»)
    private func roundSmall(_ systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack {
                let circle = Circle()
                circle
                    .fill(Color.white.opacity(0.16))
                    .overlay(circle.stroke(Color.white.opacity(0.28), lineWidth: 1))
                    .overlay(
                        LinearGradient(colors: [Color.white.opacity(0.26), .clear],
                                       startPoint: .top, endPoint: .center)
                            .clipShape(circle)
                    )
                    .shadow(color: .black.opacity(0.26), radius: 7, y: 3)
                    .frame(width: smallRoundSize, height: smallRoundSize)

                Image(systemName: systemName)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
        .buttonStyle(.plain)
        .contentShape(Circle())
    }

    // MARK: - Большая зелёная «Позвонить»
    private func roundCall(action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack {
                let circle = Circle()
                circle
                    .fill(Color.green)
                    .overlay(
                        LinearGradient(colors: [Color.white.opacity(0.28), .clear],
                                       startPoint: .top, endPoint: .center)
                            .clipShape(circle)
                    )
                    .shadow(color: .black.opacity(0.33), radius: 10, y: 4)
                    .frame(width: bigRoundSize, height: bigRoundSize)

                Image(systemName: "phone.fill")
                    .font(.system(size: 31, weight: .bold))
                    .foregroundColor(.white)
            }
        }
        .buttonStyle(.plain)
        .contentShape(Circle())
    }

    // MARK: - Логика набора/звонка
    private func append(_ s: String) {
        guard number.count < 32 else { return }
        number.append(contentsOf: s)
    }

    private func startCall() {
        let digits = number.filter { "+*#0123456789".contains($0) }
        guard !digits.isEmpty else {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            return
        }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        // SIP-вызов (вставь свой код здесь)
        // sipClient.call(digits)
        print("📞 SIP call to: \(digits)")

        // Системный вызов (только реальный iPhone). В симуляторе покажем алерт.
        if let url = URL(string: "tel://\(digits)") {
            #if targetEnvironment(simulator)
            alertMessage = "Системные звонки недоступны в симуляторе. Проверь на реальном устройстве или используй SIP-вызов."
            showCallAlert = true
            #else
            UIApplication.shared.open(url, options: [:]) { success in
                if !success {
                    alertMessage = "Не удалось открыть системную звонилку. Возможно, устройство не поддерживает сотовые вызовы. Используй встроенный SIP."
                    showCallAlert = true
                }
            }
            #endif
        }
    }
}
