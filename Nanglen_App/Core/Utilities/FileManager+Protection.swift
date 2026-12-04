import Foundation

nonisolated extension FileManager {
    func createProtectedDirectory(at url: URL) throws {
        try createDirectory(at: url, withIntermediateDirectories: true)
        let protection: [FileAttributeKey: Any] = [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication]
        try setAttributes(protection, ofItemAtPath: url.path)
        for name in (try? contentsOfDirectory(atPath: url.path)) ?? [] {
            try? setAttributes(protection, ofItemAtPath: url.appendingPathComponent(name).path)
        }
    }
}
