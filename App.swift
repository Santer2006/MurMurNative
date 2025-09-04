import SwiftUI

@main
struct MurMurNativeApp: App {
    init() {
        // ✅ Настройка TabBarAppearance
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 0.12, green: 0.12, blue: 0.12, alpha: 1.0) // фон — тёмный

        // Невыбранные иконки/текст
        appearance.stackedLayoutAppearance.normal.iconColor = .lightGray
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor.lightGray
        ]

        // Выбранная вкладка
        appearance.stackedLayoutAppearance.selected.iconColor = .systemGreen
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor.systemGreen
        ]

        // Применяем глобально
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

struct RootView: View {
    // Всегда начинаем с настроек
    @State private var showSettings = true

    var body: some View {
        MainMenuView()
            .fullScreenCover(isPresented: $showSettings) {
                SipSettingsView(onConfigured: {
                    print("✅ SIP сохранён")
                    showSettings = false   // закрываем только после сохранения
                })
            }
    }
}
