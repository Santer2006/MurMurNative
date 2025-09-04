import Foundation

final class CallHistoryStore: ObservableObject {
    static let shared = CallHistoryStore()

    @Published private(set) var calls: [RecentCall] = []
    private let storageKey = "recent_calls"
    private let maxCalls = 50

    private init() {
        load()
        if calls.isEmpty {
            calls = [
                RecentCall(contact: "+7 999 123-45-67", type: .outgoing),
                RecentCall(contact: "+7 901 234-56-78", type: .incoming),
                RecentCall(contact: "+7 495 765-43-21", type: .missed)
            ]
        }
    }

    func addCall(_ call: RecentCall) {
        calls.insert(call, at: 0)
        if calls.count > maxCalls {
            calls = Array(calls.prefix(maxCalls))
        }
        save()
    }

    func delete(_ call: RecentCall) {
        calls.removeAll { $0.id == call.id }
        save()
    }

    func clear() {
        calls.removeAll()
        save()
    }

    private func save() {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(calls) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([RecentCall].self, from: data) {
            calls = decoded
        }
    }
}
