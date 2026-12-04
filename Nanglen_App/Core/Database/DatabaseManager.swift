import Foundation
import GRDB

nonisolated final class DatabaseManager: Sendable {
    let writer: any DatabaseWriter

    init(writer: any DatabaseWriter) throws {
        self.writer = writer
        try AppDatabaseMigrator.makeMigrator().migrate(writer)
    }

    static func configuration() -> Configuration {
        var config = Configuration()
        config.foreignKeysEnabled = true
        config.label = "Nanglen"
        return config
    }

    static func onDisk(fileName: String = "nanglen.sqlite", reset: Bool = false) throws -> DatabaseManager {
        let directory = try FileManager.default.url(
            for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true
        ).appendingPathComponent("Database", isDirectory: true)
        if reset { try? FileManager.default.removeItem(at: directory) }
        try FileManager.default.createProtectedDirectory(at: directory)
        return try at(path: directory.appendingPathComponent(fileName).path)
    }

    static func at(path: String) throws -> DatabaseManager {
        let pool = try DatabasePool(path: path, configuration: configuration())
        return try DatabaseManager(writer: pool)
    }

    static func inMemory() throws -> DatabaseManager {
        let queue = try DatabaseQueue(configuration: configuration())
        return try DatabaseManager(writer: queue)
    }

    func tableNames() throws -> [String] {
        try writer.read { db in
            try String.fetchAll(db, sql: "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%' AND name NOT LIKE 'grdb_%' ORDER BY name")
        }
    }
}

