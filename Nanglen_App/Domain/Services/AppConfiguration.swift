import Foundation

nonisolated struct AppConfiguration: Sendable {
    var searchDebounce: Duration = .milliseconds(350)
    var minimumQueryLength = 2
    var searchPageSize = 20
    var defaultCenter = GeoPoint(latitude: 13.7457, longitude: 100.5341)
    var verification = VerificationPolicy.default
    var venueCacheFreshness: TimeInterval = 15 * 60
    var venueCacheMaxAge: TimeInterval = 7 * 24 * 60 * 60
    var venueCacheMaxEntries = 2_000
    var venueDetailCacheMaxEntries = 300
    var reviewMaxBodyLength = 500
    var reviewMaxTags = ReviewTag.catalog.count
    var reviewMaxPhotos = 5
    var reviewMediaAutoApprove = true
    var submissionMaxPhotos = 5
    var mediaMaxBytes = 5 * 1_024 * 1_024
    var filter = FilterLimits()
    var ranker = VenueRanker()
    static let emailOTPLength = 6

    static let standard = AppConfiguration()

    nonisolated struct FilterLimits: Sendable, Equatable {
        var distanceMinMeters: Double = 500
        var distanceMaxMeters: Double = 20_000
        var distanceStepMeters: Double = 500
        var distanceDefaultMeters: Double = 3_000
        var ratingStep: Double = 0.5
        var maxTags = VenueFilter.goodForTags.count

        var tagSelectionLimit: Int? { maxTags >= VenueFilter.goodForTags.count ? nil : maxTags }

        func snappedDistance(_ meters: Double) -> Double {
            let step = max(distanceStepMeters, 1)
            let snapped = distanceMinMeters + ((meters - distanceMinMeters) / step).rounded() * step
            return min(max(snapped, distanceMinMeters), distanceMaxMeters)
        }

        func snappedRating(_ rating: Double?) -> Double? {
            guard let rating, rating > 0 else { return nil }
            let step = max(ratingStep, 0.1)
            return min(max((rating / step).rounded() * step, step), 5)
        }
    }

    func merged(with remote: RemoteConfigValues) -> AppConfiguration {
        var result = self
        func positive(_ value: Double?) -> Double? { value.flatMap { $0 > 0 && $0.isFinite ? $0 : nil } }
        func count(_ value: Double?) -> Int? { positive(value).map { Int($0.rounded()) } }

        if let value = count(remote.reviewBodyMaxChars) { result.reviewMaxBodyLength = value }
        if let value = count(remote.reviewMaxTags) { result.reviewMaxTags = value }
        if let value = count(remote.reviewMaxPhotos) { result.reviewMaxPhotos = min(value, 10) }
        if let value = remote.reviewMediaAutoApprove { result.reviewMediaAutoApprove = value }
        if let value = count(remote.submissionMaxPhotos) { result.submissionMaxPhotos = min(value, 10) }
        if let value = count(remote.mediaMaxBytes) { result.mediaMaxBytes = value }
        if let value = positive(remote.visitRadiusMeters) { result.verification.radiusMeters = value }
        if let value = positive(remote.visitMaxAccuracyMeters) { result.verification.maxHorizontalAccuracy = value }
        if let value = positive(remote.visitMaxLocationAgeSeconds) { result.verification.maxLocationAge = value }

        if let value = count(remote.filterMaxTags) { result.filter.maxTags = value }
        var filter = result.filter
        if let value = positive(remote.filterDistanceMinMeters) { filter.distanceMinMeters = value }
        if let value = positive(remote.filterDistanceMaxMeters) { filter.distanceMaxMeters = value }
        if let value = positive(remote.filterDistanceStepMeters) { filter.distanceStepMeters = value }
        if let value = positive(remote.filterDistanceDefaultMeters) { filter.distanceDefaultMeters = value }
        if let value = positive(remote.filterRatingStep), value <= 1 { filter.ratingStep = value }
        if filter.distanceMinMeters < filter.distanceMaxMeters {
            filter.distanceDefaultMeters = min(max(filter.distanceDefaultMeters, filter.distanceMinMeters), filter.distanceMaxMeters)
            result.filter = filter
        } else {
            result.filter.ratingStep = filter.ratingStep
        }
        return result
    }
}

nonisolated struct RemoteConfigValues: Codable, Hashable, Sendable {
    var reviewBodyMaxChars: Double?
    var reviewMaxTags: Double?
    var reviewMaxPhotos: Double?
    var reviewMediaAutoApprove: Bool?
    var submissionMaxPhotos: Double?
    var mediaMaxBytes: Double?
    var filterMaxTags: Double?
    var filterDistanceMinMeters: Double?
    var filterDistanceMaxMeters: Double?
    var filterDistanceStepMeters: Double?
    var filterDistanceDefaultMeters: Double?
    var filterRatingStep: Double?
    var visitRadiusMeters: Double?
    var visitMaxAccuracyMeters: Double?
    var visitMaxLocationAgeSeconds: Double?

    enum CodingKeys: String, CodingKey {
        case reviewBodyMaxChars = "review_body_max_chars"
        case reviewMaxTags = "review_max_tags"
        case reviewMaxPhotos = "review_max_photos"
        case reviewMediaAutoApprove = "review_media_auto_approve"
        case submissionMaxPhotos = "submission_max_photos"
        case mediaMaxBytes = "media_max_bytes"
        case filterMaxTags = "filter_max_tags"
        case filterDistanceMinMeters = "filter_distance_min_m"
        case filterDistanceMaxMeters = "filter_distance_max_m"
        case filterDistanceStepMeters = "filter_distance_step_m"
        case filterDistanceDefaultMeters = "filter_distance_default_m"
        case filterRatingStep = "filter_rating_step"
        case visitRadiusMeters = "visit_radius_m"
        case visitMaxAccuracyMeters = "visit_max_accuracy_m"
        case visitMaxLocationAgeSeconds = "visit_max_location_age_s"
    }

    init(reviewBodyMaxChars: Double? = nil, reviewMaxTags: Double? = nil, reviewMaxPhotos: Double? = nil,
         reviewMediaAutoApprove: Bool? = nil, submissionMaxPhotos: Double? = nil, mediaMaxBytes: Double? = nil,
         filterMaxTags: Double? = nil, filterDistanceMinMeters: Double? = nil, filterDistanceMaxMeters: Double? = nil,
         filterDistanceStepMeters: Double? = nil, filterDistanceDefaultMeters: Double? = nil, filterRatingStep: Double? = nil,
         visitRadiusMeters: Double? = nil, visitMaxAccuracyMeters: Double? = nil, visitMaxLocationAgeSeconds: Double? = nil) {
        self.reviewBodyMaxChars = reviewBodyMaxChars
        self.reviewMaxTags = reviewMaxTags
        self.reviewMaxPhotos = reviewMaxPhotos
        self.reviewMediaAutoApprove = reviewMediaAutoApprove
        self.submissionMaxPhotos = submissionMaxPhotos
        self.mediaMaxBytes = mediaMaxBytes
        self.filterMaxTags = filterMaxTags
        self.filterDistanceMinMeters = filterDistanceMinMeters
        self.filterDistanceMaxMeters = filterDistanceMaxMeters
        self.filterDistanceStepMeters = filterDistanceStepMeters
        self.filterDistanceDefaultMeters = filterDistanceDefaultMeters
        self.filterRatingStep = filterRatingStep
        self.visitRadiusMeters = visitRadiusMeters
        self.visitMaxAccuracyMeters = visitMaxAccuracyMeters
        self.visitMaxLocationAgeSeconds = visitMaxLocationAgeSeconds
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        func number(_ key: CodingKeys) -> Double? {
            if let value = try? container.decodeIfPresent(Double.self, forKey: key) { return value }
            if let text = try? container.decodeIfPresent(String.self, forKey: key) { return Double(text) }
            return nil
        }
        reviewBodyMaxChars = number(.reviewBodyMaxChars)
        reviewMaxTags = number(.reviewMaxTags)
        reviewMaxPhotos = number(.reviewMaxPhotos)
        if let flag = try? container.decodeIfPresent(Bool.self, forKey: .reviewMediaAutoApprove) {
            reviewMediaAutoApprove = flag
        } else {
            reviewMediaAutoApprove = number(.reviewMediaAutoApprove).map { $0 == 1 }
        }
        submissionMaxPhotos = number(.submissionMaxPhotos)
        mediaMaxBytes = number(.mediaMaxBytes)
        filterMaxTags = number(.filterMaxTags)
        filterDistanceMinMeters = number(.filterDistanceMinMeters)
        filterDistanceMaxMeters = number(.filterDistanceMaxMeters)
        filterDistanceStepMeters = number(.filterDistanceStepMeters)
        filterDistanceDefaultMeters = number(.filterDistanceDefaultMeters)
        filterRatingStep = number(.filterRatingStep)
        visitRadiusMeters = number(.visitRadiusMeters)
        visitMaxAccuracyMeters = number(.visitMaxAccuracyMeters)
        visitMaxLocationAgeSeconds = number(.visitMaxLocationAgeSeconds)
    }
}
