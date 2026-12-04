import Foundation

enum DataChange: Equatable {
    case favoritesChanged(venueID: UUID)
    case reviewSubmitted(venueID: UUID)
    case submissionsChanged
    case moderationChanged
    case sessionChanged
    case cacheCleared
    case configurationChanged
}

final class DataChangeNotifier {
    private struct Entry {
        weak var owner: AnyObject?
        let handler: (DataChange) -> Void
    }

    private var entries: [Entry] = []

    func subscribe(_ owner: AnyObject, handler: @escaping (DataChange) -> Void) {
        entries.removeAll { $0.owner == nil }
        entries.append(Entry(owner: owner, handler: handler))
    }

    func publish(_ change: DataChange) {
        entries.removeAll { $0.owner == nil }
        entries.forEach { $0.handler(change) }
    }
}
