import SwiftUI

struct ContentView: View {
    var body: some View {
        MainMenuView()
            .preferredColorScheme(.dark) // фиксируем тёмную тему, чтобы белый текст был читаем
    }
}

#Preview {
    ContentView()
}
