import Foundation
import os

final class RemoteConfigService {
    private(set) var current: AppConfiguration
    private(set) var remoteValues: RemoteConfigValues?
    private let base: AppConfiguration
    private let remote: ConfigRemote
    private let cache: RemoteConfigCaching
    private let notifier: DataChangeNotifier?
    private var refreshTask: Task<Void, Never>?
    private let logger = Logger(subsystem: "Mach.Nanglen-App", category: "RemoteConfig")

    init(base: AppConfiguration, remote: ConfigRemote, cache: RemoteConfigCaching, notifier: DataChangeNotifier? = nil) {
        self.base = base
        self.remote = remote
        self.cache = cache
        self.notifier = notifier
        if let cached = cache.cachedRemoteConfig() {
            remoteValues = cached
            current = base.merged(with: cached)
        } else {
            current = base
        }
    }

    func refresh() async {
        if let refreshTask { return await refreshTask.value }
        let task = Task { [weak self] in
            guard let self else { return }
            do {
                let values = try await remote.publicConfig()
                apply(values)
                cache.storeRemoteConfig(values)
            } catch {
                logger.notice("Remote config unavailable, using \(self.remoteValues == nil ? "defaults" : "cached values", privacy: .public)")
            }
        }
        refreshTask = task
        await task.value
        refreshTask = nil
    }

    func apply(_ values: RemoteConfigValues) {
        guard values != remoteValues else { return }
        remoteValues = values
        current = base.merged(with: values)
        notifier?.publish(.configurationChanged)
    }
}

protocol RemoteConfigCaching: AnyObject {
    func cachedRemoteConfig() -> RemoteConfigValues?
    func storeRemoteConfig(_ values: RemoteConfigValues)
}

final class InMemoryRemoteConfigCache: RemoteConfigCaching {
    var values: RemoteConfigValues?
    init(values: RemoteConfigValues? = nil) { self.values = values }
    func cachedRemoteConfig() -> RemoteConfigValues? { values }
    func storeRemoteConfig(_ values: RemoteConfigValues) { self.values = values }
}

final class LocalRemoteConfigCache: RemoteConfigCaching {
    private let cache: LocalCache
    init(cache: LocalCache) { self.cache = cache }
    func cachedRemoteConfig() -> RemoteConfigValues? { cache.cachedRemoteConfig() }
    func storeRemoteConfig(_ values: RemoteConfigValues) {
        let cache = cache
        Task { try? await cache.storeRemoteConfig(values) }
    }
}
