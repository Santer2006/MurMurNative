import Foundation

struct RecentCall: Identifiable, Codable {
    enum CallType: String, Codable {
        case outgoing, incoming, missed
    }

    let id: UUID
    let contact: String
    let date: Date
    let duration: TimeInterval
    let type: CallType

    init(contact: String,
         date: Date = Date(),
         duration: TimeInterval = 0,
         type: CallType = .outgoing) {
        self.id = UUID()
        self.contact = contact
        self.date = date
        self.duration = duration
        self.type = type
    }
}
