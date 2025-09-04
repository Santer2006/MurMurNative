import SwiftUI

struct MainMenuView: View {
    @State private var selectedTab = 0
    @State private var showingSettings = false
    @ObservedObject private var history = CallHistoryStore.shared

    var body: some View {
        TabView(selection: $selectedTab) {

            // 📞 Позвонить
            NavigationView {
                DialerView()
                    .navigationBarTitle("", displayMode: .inline)
                    .toolbar {
                        // центр — плашка статуса
                        ToolbarItem(placement: .principal) {
                            StatusIndicatorView(
                                isRegistered: true, // подставь реальный SIP-статус
                                missedCalls: history.calls.filter { $0.type == .missed }.count,
                                newMessages: 1,
                                onMissedCallsTap: { selectedTab = 1 }, // → История
                                onMessagesTap:   { selectedTab = 2 }  // → Сообщения
                            )
                        }
                        // справа — шестерёнка
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button { showingSettings = true } label: {
                                Image(systemName: "gearshape.fill")
                                    .foregroundColor(.white)
                            }
                        }
                    }
            }
            // полноэкранные SIP-настройки
            .fullScreenCover(isPresented: $showingSettings) {
                SipSettingsView(onConfigured: { showingSettings = false })
            }
            .tabItem { Label("Позвонить", systemImage: "phone.fill") }
            .tag(0)

            // 🕒 История
            NavigationView {
                RecentsView()
                    .navigationBarTitle("", displayMode: .inline)
            }
            .tabItem { Label("История", systemImage: "clock.fill") }
            .tag(1)

            // 💬 Сообщения
            NavigationView {
                MessagesView()
                    .navigationBarTitle("Сообщения", displayMode: .inline)
            }
            .tabItem { Label("Сообщения", systemImage: "message.fill") }
            .tag(2)

            // 👥 Контакты
            NavigationView {
                ContactsView()
                    .navigationBarTitle("", displayMode: .inline)
            }
            .tabItem { Label("Контакты", systemImage: "person.2.fill") }
            .tag(3)
        }
        // При старте звонка из Истории → перейти на вкладку «Позвонить»
        .onReceive(NotificationCenter.default.publisher(for: .startCallRequested)) { _ in
            selectedTab = 0
        }
    }
}
