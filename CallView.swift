import SwiftUI

struct CallView: View {
    var number: String
    @Environment(\.dismiss) private var dismiss   // для возврата назад

    var body: some View {
        ZStack {
            // фон: градиент с чёрного в синий
            LinearGradient(
                gradient: Gradient(colors: [Color.black, Color.blue.opacity(0.8)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                // заголовок
                Text("Вызов")
                    .font(.title)
                    .foregroundColor(.white)

                // номер
                Text(number)
                    .font(.largeTitle)
                    .foregroundColor(.white)
                    .padding()

                Spacer()

                // 🔴 кнопка завершения звонка
                Button(action: { dismiss() }) {
                    Image(systemName: "phone.down.fill")
                        .font(.system(size: 28))
                        .frame(width: 80, height: 80)
                        .background(Color.red)
                        .foregroundColor(.white)
                        .clipShape(Circle())
                        .shadow(radius: 8)
                }
                .padding(.bottom, 40)
            }
        }
        // системная стрелка остаётся, но без текста —
        // это обеспечивается в DialerView через .navigationTitle("")
    }
}

#Preview {
    CallView(number: "+7 999 123-45-67")
}
