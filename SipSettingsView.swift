import SwiftUI

struct SipSettingsView: View {
    @State private var login: String = UserDefaults.standard.string(forKey: "sipLogin") ?? ""
    @State private var password: String = UserDefaults.standard.string(forKey: "sipPassword") ?? ""

    var onConfigured: () -> Void

    @State private var registered = false
    @State private var tried = false

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color.blue.opacity(0.9), Color.black]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                Text("Регистрация SIP")
                    .font(.title2).bold()
                    .foregroundColor(.white)
                    .padding(.top, 30)

                VStack(spacing: 16) {
                    TextField("Номер / Login", text: $login)
                        .textFieldStyle(.roundedBorder)
                        .textInputAutocapitalization(.never)
                        .padding(.horizontal)

                    SecureField("Пароль / Password", text: $password)
                        .textFieldStyle(.roundedBorder)
                        .padding(.horizontal)
                }

                Button {
                    UserDefaults.standard.set(login, forKey: "sipLogin")
                    UserDefaults.standard.set(password, forKey: "sipPassword")

                    if !login.isEmpty && !password.isEmpty {
                        registered = true
                        tried = true
                        onConfigured()   // 🔥 теперь переключает RootView на MainMenu
                    } else {
                        registered = false
                        tried = true
                    }
                } label: {
                    Text("Сохранить")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal)

                if tried {
                    if registered {
                        Label("Зарегистрирован", systemImage: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.headline)
                            .padding(.top, 8)
                    } else {
                        Label("Ошибка регистрации", systemImage: "xmark.circle.fill")
                            .foregroundColor(.red)
                            .font(.headline)
                            .padding(.top, 8)
                    }
                }

                Spacer()

                Text("Введите данные SIP-аккаунта для подключения.\nЭти данные вы получите на сайте murmurbot.ru")
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white.opacity(0.7))
                    .padding(.horizontal)
                    .padding(.bottom, 30)
            }
        }
    }
}

// // #Preview {
// //     SipSettingsView(onConfigured: {})
// // }
