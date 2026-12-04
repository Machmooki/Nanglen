import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    private(set) lazy var container = AppContainer.live()

    private(set) var startupTask: Task<Void, Never>?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let session = container.session
        let sessionStart = Task { try? await session.start() }
        let remoteConfig = container.remoteConfig
        let configRefresh = Task { await remoteConfig.refresh() }
        container.startMaintenance()
        startupTask = Task {
            _ = await sessionStart.value
            await configRefresh.value
        }
        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }
}
