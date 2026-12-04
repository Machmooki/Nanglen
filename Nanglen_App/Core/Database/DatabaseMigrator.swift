import Foundation
import GRDB

nonisolated enum AppDatabaseMigrator {
    static func makeMigrator() -> DatabaseMigrator {
        var migrator = DatabaseMigrator()
        V1InitialSchema.register(in: &migrator)
        V2CacheAndLegacyArchive.register(in: &migrator)
        V3ProductionHardening.register(in: &migrator)
        return migrator
    }
}
