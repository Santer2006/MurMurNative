import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            Text("Звонки экран")
                .tabItem {
                    Label("Звонки", systemImage: "phone")
                }

            NavigationStack {
                ContactsView()
            }
            .tabItem {
                Label("Контакты", systemImage: "person.2")
            }

            Text("Настройки экран")
                .tabItem {
                    Label("Настройки", systemImage: "gearshape")
                }
        }
    }
}

#Preview {
    ContentView()
}
