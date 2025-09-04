import SwiftUI

struct CallScreen: View {
    var number: String

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color.green.opacity(0.9), Color.black]),
                startPoint: .topLeading, endPoint: .bottomTrailing
            ).ignoresSafeArea()

            VStack(spacing: 20) {
                Text("Звонок: \(number)")
                    .foregroundColor(.white)
                    .font(.largeTitle)
                    .padding()

                Spacer()

                Button(action: {
                    // тут позже будет логика завершения звонка
                }) {
                    Image(systemName: "phone.down.fill")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.red)
                        .clipShape(Circle())
                }
                .padding(.bottom, 40)
            }
        }
    }
}

#Preview {
    CallScreen(number: "+7 999 123-45-67")
}
