import MapKit
import UIKit

final class MapCoordinator {
    func openInAppleMaps(_ venue: VenueSummary, appleMapsID: String? = nil) async {
        let item = await resolveMapItem(for: venue, appleMapsID: appleMapsID)
        item.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDefault])
    }

    private func resolveMapItem(for venue: VenueSummary, appleMapsID: String?) async -> MKMapItem {
        if let appleMapsID, let identifier = MKMapItem.Identifier(rawValue: appleMapsID),
           let item = try? await MKMapItemRequest(mapItemIdentifier: identifier).mapItem {
            return item
        }
        let location = CLLocation(latitude: venue.coordinate.latitude, longitude: venue.coordinate.longitude)
        let address = venue.address.flatMap { MKAddress(fullAddress: $0, shortAddress: nil) }
        let item = MKMapItem(location: location, address: address)
        item.name = venue.name
        return item
    }
}
