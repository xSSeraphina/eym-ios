import UIKit
import WebKit

final class ViewController: UIViewController, WKNavigationDelegate {
    private let webView: WKWebView

    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        configuration.allowsAirPlayForMediaPlayback = true
        configuration.allowsPictureInPictureMediaPlayback = true
        configuration.applicationNameForUserAgent = "EYMiPhone"

        // Uygulama içinde APK indirme düğmesi anlamsız; gizle.
        // navigator.audioSession: iOS 16.4+ WebRTC oturum tipini chromium/WebKit'e bildirir.
        let bootstrap = """
        (function () {
          window.__EYM_IOS_APP = true;
          try {
            if (navigator.audioSession && navigator.audioSession.type !== 'play-and-record') {
              navigator.audioSession.type = 'play-and-record';
            }
          } catch (e) {}
          function hideApk() {
            document.querySelectorAll('.apk-indir').forEach(function (el) {
              el.style.setProperty('display', 'none', 'important');
            });
          }
          document.addEventListener('DOMContentLoaded', hideApk);
          setTimeout(hideApk, 300);
          setTimeout(hideApk, 1500);
          setTimeout(hideApk, 5000);
          new MutationObserver(hideApk).observe(document.documentElement || document, {
            childList: true, subtree: true
          });
        })();
        """
        configuration.userContentController.addUserScript(
            WKUserScript(source: bootstrap, injectionTime: .atDocumentStart, forMainFrameOnly: true)
        )

        webView = WKWebView(frame: .zero, configuration: configuration)
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        webView.navigationDelegate = self
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)
        NSLayoutConstraint.activate([
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.topAnchor.constraint(equalTo: view.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        webView.load(URLRequest(url: URL(string: "https://eym-sunucu.eymsera.workers.dev/")!))
    }

    override var prefersStatusBarHidden: Bool { true }
}
