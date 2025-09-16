import Foundation

// Теперь String можно использовать как Identifiable
extension String: Identifiable {
    public var id: String { self }
}
