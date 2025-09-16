import SwiftUI

struct MessageComposeView: View {
    @Environment(\.dismiss) private var dismiss
    let number: String

    @State private var text: String = ""

    // единый фиолетовый фон (как в приложении)
    private let murmurGradient = LinearGradient(
        colors: [
            Color(red: 28/255, green: 0/255, blue: 70/255),
            Color(red: 58/255, green: 0/255, blue: 120/255)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                HStack {
                    Text("Кому:")
                        .foregroundColor(.white.opacity(0.7))
                    Text(number)
                        .foregroundColor(.white)
                        .font(.headline)
                    Spacer()
                }
                .padding(.horizontal)

                TextEditor(text: $text)
                    .frame(minHeight: 200)
                    .padding(8)
                    .background(Color.white.opacity(0.08))
                    .cornerRadius(12)
                    .foregroundColor(.white)
                    .scrollContentBackground(.hidden)

                Button {
                    sendMessage()
                } label: {
                    Text("Отправить")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .padding(.horizontal)

                Spacer()
            }
            .padding(.top, 16)
            .background(murmurGradient.ignoresSafeArea())
            .navigationTitle("Новое сообщение")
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

    private func sendMessage() {
        print("✉️ Отправлено сообщение на \(number): \(text)")
        dismiss()
    }
}
