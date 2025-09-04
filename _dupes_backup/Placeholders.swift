import SwiftUI

struct CallScreen: View {
    let number: String
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Text("Звонок: \(number)")
                .foregroundColor(.white)
                .font(.largeTitle)
        }
    }
}

struct MessagesView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Text("Сообщения")
                .foregroundColor(.white)
                .font(.title)
        }
    }
}

struct ContactsView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Text("Контакты")
                .foregroundColor(.white)
                .font(.title)
        }
    }
}
