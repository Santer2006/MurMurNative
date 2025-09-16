import Foundation
import Combine

/// Шина событий для работы с сообщениями (singleton)
class MessagesBus: ObservableObject {
    static let shared = MessagesBus()
    
    /// Если пришёл номер → MessagesView его поймает
    @Published var openChatNumber: String? = nil
    
    private var cancellables = Set<AnyCancellable>()
    
    private init() {
        // Подписываемся на событие "открыть чат"
        NotificationCenter.default.publisher(for: .openChatRequested)
            .compactMap { $0.userInfo?["number"] as? String }
            .sink { [weak self] number in
                self?.openChatNumber = number
            }
            .store(in: &cancellables)
    }
}
