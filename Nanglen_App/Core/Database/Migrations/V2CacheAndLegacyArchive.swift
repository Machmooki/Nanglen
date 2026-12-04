import Foundation
import GRDB

nonisolated enum V2CacheAndLegacyArchive {
    static let identifier = "v2_cache_and_legacy_archive"

    static func register(in migrator: inout DatabaseMigrator) {
        migrator.registerMigration(identifier) { db in
            try db.create(table: "cached_venues") { t in
                t.primaryKey("id", .text)
                t.column("name", .text).notNull()
                t.column("category", .text).notNull()
                t.column("latitude", .double).notNull()
                t.column("longitude", .double).notNull()
                t.column("payload", .blob).notNull()
                t.column("cached_at", .datetime).notNull()
            }
            try db.create(index: "idx_cached_venues_coordinate", on: "cached_venues", columns: ["latitude", "longitude"])
            try db.create(index: "idx_cached_venues_cached_at", on: "cached_venues", columns: ["cached_at"])

            try db.create(table: "cached_favorites") { t in
                t.column("user_id", .text).notNull()
                t.column("venue_id", .text).notNull()
                t.column("position", .integer).notNull()
                t.column("cached_at", .datetime).notNull()
                t.primaryKey(["user_id", "venue_id"])
            }

            try db.create(table: "local_drafts") { t in
                t.primaryKey("key", .text)
                t.column("payload", .blob).notNull()
                t.column("updated_at", .datetime).notNull()
            }
        }
    }
}
