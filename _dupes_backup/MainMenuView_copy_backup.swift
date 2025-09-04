import SwiftUI

struct MainMenuView: View {
    @State private var showingSettings = false   // для окна настроек

    var body: some View {
        TabView {
            // 📞 Звонилка
            NavigationView {
                DialerView()
                    .navigationBarTitle("Позвонить", displayMode: .inline)
                    .toolbar {
                        // 🔵 Индикатор слева
                        ToolbarItemGroup(placement: .navigationBarLeading) {
                            StatusIndicatorView(
                                isRegistered: true,
                                missedCalls: 2,
                                newMessages: 1
                            )
                        }
                        // ⚙️ Кнопка справа
                        ToolbarItemGroup(placement: .navigationBarTrailing) {
                            Button {
                                showingSettings = true
                            } label: {
                                Image(systemName: "gearshape.fill")
                                    .foregroundColor(.white)
                            }
                        }
                    }
            }
            .fullScreenCover(isPresented: $showingSettings) {
                SipSettingsView(onConfigured: {
                    showingSettings = false
                })
            }
            .tabItem {
                Label("Позвонить", systemImage: "phone.fill")
            }

            // 🕒 История
            NavigationView {
                RecentsView()
                    .navigationBarTitle("История", displayMode: .inline)
                    .toolbar {
                        ToolbarItemGroup(placement: .navigationBarLeading) {
                            StatusIndicatorView(isRegistered: true)
                        }
                    }
            }
            .tabItem {
                Label("История", systemImage: "clock.fill")
            }

            // 💬 Сообщения
            NavigationView {
                MessagesView()
                    .navigationBarTitle("Сообщения", displayMode: .inline)
                    .toolbar {
                        ToolbarItemGroup(placement: .navigationBarLeading) {
                            StatusIndicatorView(isRegistered: true, newMessages: 3)
                        }
                    }
            }
            .tabItem {
                Label("Сообщения", systemImage: "message.fill")
            }

            // 👥 Контакты
            NavigationView {
                ContactsView()
                    .navigationBarTitle("Контакты", displayMode: .inline)
                    .toolbar {
                        ToolbarItemGroup(placement: .navigationBarLeading) {
                            StatusIndicatorView(isRegistered: true)
                        }
                    }
            }
            .tabItem {
                Label("Контакты", systemImage: "person.2.fill")
            }
        }
    }
}

// 📞 Экран звонка — КЛАВИАТУРА
struct DialerView: View {
    @State private var number: String = ""

    private let rows: [[String]] = [
        ["1","2","3"],
        ["4","5","6"],
        ["7","8","9"],
        ["*","0","#"]
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color.blue.opacity(0.9), Color.black]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                VStack(spacing: 4) {
                    if number.isEmpty {
                        Text("Введите номер")
                            .font(.system(size: 28, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                        Text("Enter number")
                            .font(.footnote)
                            .foregroundColor(.white.opacity(0.6))
                    } else {
                        Text(number)
                            .font(.system(size: 34, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                    }
                }
                .padding(.top, 16)

                Spacer()

                VStack(spacing: 14) {
                    ForEach(rows, id: \.self) { row in
                        HStack(spacing: 14) {
                            ForEach(row, id: \.self) { key in
                                KeyButton(title: key) {
                                    tap(key: key)
                                }
                                .simultaneousGesture(LongPressGesture(minimumDuration: 0.6).onEnded { _ in
                                    if key == "0" { tap(key: "+") }
                                })
                            }
                        }
                    }
                }

                HStack(spacing: 24) {
                    Button {
                        if !number.isEmpty { number.removeLast() }
                    } label: {
                        Image(systemName: "delete.left")
                            .font(.system(size: 24, weight: .semibold))
                            .frame(width: 64, height: 64)
                            .background(Color.white.opacity(0.15))
                            .foregroundColor(.white)
                            .clipShape(Circle())
                    }
                    .disabled(number.isEmpty)
                    .opacity(number.isEmpty ? 0.4 : 1.0)

                    Button {
                        print("📞 CALL -> \(number)")
                    } label: {
                        Image(systemName: "phone.fill")
                            .font(.system(size: 28, weight: .bold))
                            .frame(width: 80, height: 80)
                            .background(Color.green)
                            .foregroundColor(.white)
                            .clipShape(Circle())
                            .shadow(radius: 8)
                    }
                    .disabled(number.isEmpty)
                    .opacity(number.isEmpty ? 0.6 : 1.0)

                    Button {
                        number.removeAll()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24, weight: .semibold))
                            .frame(width: 64, height: 64)
                            .background(Color.white.opacity(0.15))
                            .foregroundColor(.white)
                            .clipShape(Circle())
                    }
                    .disabled(number.isEmpty)
                    .opacity(number.isEmpty ? 0.4 : 1.0)
                }
                .padding(.bottom, 28)
            }
            .padding(.horizontal, 24)
        }
    }

    private func tap(key: String) {
        guard number.count < 24 else { return }
        number.append(contentsOf: key)
        #if os(iOS)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
    }
}

struct KeyButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 28, weight: .semibold, design: .rounded))
                .frame(width: 90, height: 70)
                .background(Color.white.opacity(0.12))
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }
}

// 🕒 История звонков
struct RecentsView: View {
    let recentCalls = [
        ("+7 999 123-45-67", "Исходящий"),
        ("+7 901 234-56-78", "Входящий"),
        ("+7 495 765-43-21", "Пропущенный")
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color.purple, Color.black]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 12) {
                ForEach(recentCalls, id: \.0) { call in
                    HStack {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(call.0)
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)

                            HStack(spacing: 6) {
                                icon(for: call.1)
                                Text(call.1)
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(color(for: call.1))
                            }
                        }
                        Spacer()
                        Image(systemName: "phone.fill")
                            .foregroundColor(.green)
                            .font(.system(size: 20, weight: .bold))
                    }
                    .padding()
                    .background(Color.black.opacity(0.35))
                    .cornerRadius(12)
                    .shadow(radius: 3)
                    .padding(.horizontal)
                }
                Spacer()
            }
            .padding(.top, 10)
        }
    }

    private func icon(for type: String) -> some View {
        switch type {
        case "Исходящий": return Image(systemName: "arrow.up.right").foregroundColor(.green)
        case "Входящий": return Image(systemName: "arrow.down.left").foregroundColor(.blue)
        case "Пропущенный": return Image(systemName: "xmark.circle.fill").foregroundColor(.red)
        default: return Image(systemName: "questionmark").foregroundColor(.gray)
        }
    }

    private func color(for type: String) -> Color {
        switch type {
        case "Исходящий": return .green
        case "Входящий": return .blue
        case "Пропущенный": return .red
        default: return .gray
        }
    }
}

// 💬 Сообщения
struct MessagesView: View {
    let chats = [
        ("+7 999 123-45-67", "Привет! Как дела?"),
        ("+7 901 234-56-78", "Звони позже, я занят."),
        ("+7 495 765-43-21", "Ок, жду.")
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color.green.opacity(0.9), Color.black]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 12) {
                ForEach(chats, id: \.0) { chat in
                    HStack {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(chat.0)
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                            Text(chat.1)
                                .font(.system(size: 15))
                                .foregroundColor(.white.opacity(0.8))
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .padding()
                    .background(Color.black.opacity(0.35))
                    .cornerRadius(12)
                    .shadow(radius: 3)
                    .padding(.horizontal)
                }
                Spacer()
            }
            .padding(.top, 10)
        }
    }
}
