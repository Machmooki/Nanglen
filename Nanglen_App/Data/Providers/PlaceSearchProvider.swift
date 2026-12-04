import Foundation

protocol PlaceSearchProvider: AnyObject {
    func search(query: String, region: SearchRegion, categoryHint: VenueCategory?) async throws -> [PlaceCandidate]
    func discover(category: VenueCategory?, region: SearchRegion) async throws -> [PlaceCandidate]
}

nonisolated enum PlaceSearchError: Error, Sendable {
    case noResults
    case unavailable(String)
}
