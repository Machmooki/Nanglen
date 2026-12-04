import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    private static let startupTimeout: Duration = .seconds(4)

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard scene is UIWindowScene,
              let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let container = appDelegate.container
        AppStyles.applyGlobalAppearance(to: window)

        guard let tabBarController = window?.rootViewController as? UITabBarController else {
            assertionFailure("Main.storyboard's initial view controller must be the tab bar controller")
            return
        }
        for child in tabBarController.viewControllers ?? [] {
            let root = (child as? UINavigationController)?.viewControllers.first ?? child
            (root as? AppContainerConfigurable)?.configure(with: container)
        }

        if let window, !ProcessInfo.processInfo.arguments.contains("-NanglenSkipSplash") {
            showSplash(in: window, startup: appDelegate.startupTask)
        }
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        (UIApplication.shared.delegate as? AppDelegate)?.container.pendingUploadService.trigger()
    }

    private func showSplash(in window: UIWindow, startup: Task<Void, Never>?) {
        window.makeKeyAndVisible()
        let splash = SplashView(frame: window.bounds)
        splash.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        window.addSubview(splash)

        let deadline = ContinuousClock.now + Self.startupTimeout
        Task {
            await splash.playIntro()
            if let startup {
                await Self.wait(for: startup, until: deadline)
            }
            await splash.dismiss()
        }
    }

    private static func wait(for task: Task<Void, Never>, until deadline: ContinuousClock.Instant) async {
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let gate = ResumeOnce(continuation)
            Task {
                await task.value
                gate.resume()
            }
            Task {
                try? await Task.sleep(until: deadline)
                gate.resume()
            }
        }
    }
}

private final class ResumeOnce {
    private var continuation: CheckedContinuation<Void, Never>?

    init(_ continuation: CheckedContinuation<Void, Never>) {
        self.continuation = continuation
    }

    func resume() {
        continuation?.resume()
        continuation = nil
    }
}
