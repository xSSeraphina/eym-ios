import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    private var backgroundTask: UIBackgroundTaskIdentifier = .invalid

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = ViewController()
        window.makeKeyAndVisible()
        self.window = window

        // WKWebView'nin WebRTC oturumu uygulamanın AVAudioSession'ını kullanır.
        // Oyun öndeyken EYM sesi karışsın diye oturumu uygulama açılır açılmaz hazırla.
        AudioKeepAlive.shared.configure()
        return true
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        // Ekran kilitlense / PUBG öne geçse bile WebRTC mikrofonu ve uzak sesler yaşasın.
        AudioKeepAlive.shared.start()
        backgroundTask = application.beginBackgroundTask(withName: "eym-voice") { [weak self] in
            guard let self else { return }
            if self.backgroundTask != .invalid {
                application.endBackgroundTask(self.backgroundTask)
                self.backgroundTask = .invalid
            }
        }
    }

    func applicationWillEnterForeground(_ application: UIApplication) {
        AudioKeepAlive.shared.stop()
        if backgroundTask != .invalid {
            application.endBackgroundTask(backgroundTask)
            backgroundTask = .invalid
        }
    }
}
