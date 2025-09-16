import SwiftUI

struct MurMurScreen<Content: View>: View {
    var title: String
    var showAddButton: Bool = false
    var onAdd: (() -> Void)? = nil
    var content: () -> Content

    @Environment(\.presentationMode) private var presentationMode

    var body: some View {
        ZStack {
            // Фон MurMur
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 32/255, green: 0/255, blue: 64/255),
                    Color(red: 64/255, green: 0/255, blue: 128/255)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Верхняя панель
                HStack {
                    // ← стрелка назад
                    Button(action: {
                        NotificationCenter.default.post(name: .startCallRequested, object: nil)
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .foregroundColor(.white)
                    }

                    Spacer()

                    // Заголовок
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.white)

                    Spacer()

                    // ➕ кнопка
                    if showAddButton, let onAdd = onAdd {
                        Button(action: onAdd) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundColor(.green)
                        }
                    } else {
                        Image(systemName: "circle.fill")
                            .foregroundColor(.clear)
                    }
                }
                .padding()
                .background(Color.black.opacity(0.25)) // полупрозрачная шапка

                // Контент
                content()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}
