import SwiftUI

struct MainMenuView: View {
    @State private var selectedTab = 0
    @State private var showingSettings = false
    @ObservedObject private var history = CallHistoryStore.shared
    @State private var composingNumber: ComposingNumber? = nil

    private var missedCount: Int {
        history.calls.filter { $0.type == .missed }.count
    }

    private var unreadMessages: Int {
        1 // сюда потом можно подставить реальное число
    }

    var body: some View {
        TabView(selection: $selectedTab) {

            // 📞 Позвонить
            NavigationView {
                DialerView()
                    .navigationBarTitle("", displayMode: .inline)
                    .toolbar {
                        // справа — шестерёнка
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button { showingSettings = true } label: {
                                Image(systemName: "gearshape.fill")
                                    .foregroundColor(.white)
                            }
                        }
                    }
            }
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
            .badge(missedCount)

            // 💬 Сообщения
            NavigationView {
                MessagesView()
                    .navigationBarTitle("Сообщения", displayMode: .inline)
            }
            .tabItem { Label("Сообщения", systemImage: "message.fill") }
            .tag(2)
            .badge(unreadMessages)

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
        // При открытии чата из Истории → перейти на вкладку «Сообщения»
        .onReceive(NotificationCenter.default.publisher(for: .openChatRequested)) { _ in
            selectedTab = 2
        }
        // При создании нового сообщения из Истории → открыть MessageComposeView
        .onReceive(NotificationCenter.default.publisher(for: .composeMessageRequested)) { note in
            if let number = note.userInfo?["number"] as? String {
                composingNumber = ComposingNumber(value: number)
            }
        }
        // Экран "Новое сообщение"
        .fullScreenCover(item: $composingNumber) { composing in
            MessageComposeView(number: composing.value)
        }
    }
}
