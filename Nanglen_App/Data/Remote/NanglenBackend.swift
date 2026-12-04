import Foundation

nonisolated enum BackendError: Error, Hashable, Sendable {
    case notConfigured
    case notAuthenticated
    case registrationRequired
    case adminRequired
    case rateLimited
    case notFound
    case venueNotReviewable
    case challengeExpired
    case challengeConsumed
    case verificationInvalid
    case verificationConsumed
    case verificationExpired
    case invalidInput(String)
    case invalidStatusTransition
    case likelyDuplicate
    case providerRefExists
    case reviewRemoved
    case accountExists
    case deletionBlocked
    case invalidOTP
    case emailNotSent
    case network
    case server(String)

    static func fromServerMessage(_ message: String) -> BackendError {
        let code = message.trimmingCharacters(in: .whitespacesAndNewlines)
        switch code {
        case "not_authenticated": return .notAuthenticated
        case "registration_required": return .registrationRequired
        case "admin_required": return .adminRequired
        case "rate_limited", "too_many_open_submissions": return .rateLimited
        case "venue_not_found", "submission_not_found", "review_not_found",
             "challenge_not_found", "revision_not_found", "media_not_found":
            return .notFound
        case "venue_not_reviewable": return .venueNotReviewable
        case "challenge_expired": return .challengeExpired
        case "challenge_consumed": return .challengeConsumed
        case "verification_invalid": return .verificationInvalid
        case "verification_consumed": return .verificationConsumed
        case "verification_expired": return .verificationExpired
        case "invalid_status_transition": return .invalidStatusTransition
        case "likely_duplicate": return .likelyDuplicate
        case "provider_ref_exists": return .providerRefExists
        case "review_removed": return .reviewRemoved
        case "invalid_rating", "body_too_long", "too_many_tags", "unknown_tag", "name_required",
             "invalid_coordinate", "invalid_website_url", "reason_required", "file_too_large",
             "too_many_photos", "invalid_storage_path", "invalid_display_name", "idempotency_conflict",
             "cannot_flag_own_review", "reserved_display_name",
             "invalid_sort":
            return .invalidInput(code)
        default: return .server(code)
        }
    }

    var requiresFreshVerification: Bool {
        switch self {
        case .challengeExpired, .challengeConsumed, .verificationConsumed, .verificationExpired, .verificationInvalid: true
        default: false
        }
    }
}

nonisolated enum MediaBucket: String, Sendable {
    case venue = "venue-submission-media"
    case review = "review-media"
    case avatar = "avatars"
}

// MARK: - Remote data source contracts

protocol AuthRemote: AnyObject {
    var mode: BackendMode { get }
    func ensureSession() async throws
    func capabilities() async throws -> UserCapabilities
    func requestEmailLink(email: String) async throws
    func confirmEmailLink(email: String, code: String) async throws
    func requestEmailSignIn(email: String) async throws
    func confirmEmailSignIn(email: String, code: String) async throws
    func deleteAccount() async throws
    func updateDisplayName(_ name: String) async throws
    func updateAvatar(_ photo: PhotoUpload?) async throws
    func signOut() async throws
}

protocol VenueRemote: AnyObject {
    func searchVenues(_ query: VenueSearchQuery) async throws -> VenueSearchPage
    func venueCards(ids: [UUID], origin: GeoPoint?) async throws -> [VenueSummary]
    func venueDetail(id: UUID) async throws -> VenueDetail
    func matchProviderRefs(provider: String, externalIDs: [String]) async throws -> [String: UUID]
    func reviews(venueID: UUID, sort: ReviewSort, limit: Int, offset: Int) async throws -> ReviewPage
    func signedMediaURLs(paths: [String], bucket: MediaBucket) async throws -> [String: URL]
    func logEvent(_ name: String, venueID: UUID?) async
}

protocol ConfigRemote: AnyObject {
    func publicConfig() async throws -> RemoteConfigValues
}

protocol FavoriteRemote: AnyObject {
    func favoriteVenueIDs() async throws -> [UUID]
    func setFavorite(venueID: UUID, isFavorite: Bool) async throws
}

protocol ReviewRemote: AnyObject {
    func verificationPolicy() async throws -> VerificationPolicy
    func issueVisitChallenge(venueID: UUID) async throws -> VisitChallenge
    func verifyVisit(challengeID: UUID, reading: LocationReading) async throws -> VisitVerificationResult
    func submitReview(_ submission: ReviewSubmission) async throws -> ReviewSubmissionResult
    func uploadReviewPhoto(revisionID: UUID, photo: PhotoUpload) async throws
    func flagReview(id: UUID, reason: FlagReason, note: String?) async throws
}

protocol SubmissionRemote: AnyObject {
    func createSubmission(_ draft: VenueSubmissionDraft) async throws -> SubmissionReceipt
    func resubmit(id: UUID, draft: VenueSubmissionDraft) async throws
    func withdrawSubmission(id: UUID) async throws
    func uploadSubmissionPhoto(submissionID: UUID, photo: PhotoUpload) async throws
    func mySubmissions() async throws -> [VenueSubmission]
    func submissionPhotos(submissionID: UUID) async throws -> [SubmissionPhoto]
    func removeSubmissionPhoto(id: UUID) async throws
}

protocol AdminRemote: AnyObject {
    func adminSubmissions(status: SubmissionStatus) async throws -> [AdminSubmissionRow]
    func adminSubmissionDetail(id: UUID) async throws -> AdminSubmissionDetail
    func adminDecide(submissionID: UUID, decision: AdminSubmissionDecision) async throws
    func adminFlaggedReviews() async throws -> [AdminFlaggedReview]
    func adminModerateReview(id: UUID, status: ReviewStatus, reason: String) async throws
}

typealias NanglenBackend = AuthRemote & ConfigRemote & VenueRemote & FavoriteRemote & ReviewRemote & SubmissionRemote & AdminRemote
