import SwiftUI
import WebKit

@main
struct EditorFotosApp: App {
    var body: some Scene {
        WindowGroup {
            WebContainer()
                .ignoresSafeArea()
                .background(Color(red: 16 / 255, green: 16 / 255, blue: 18 / 255))
                .preferredColorScheme(.dark)
        }
    }
}

struct WebContainer: UIViewRepresentable {
    func makeCoordinator() -> Bridge { Bridge() }

    func makeUIView(context: Context) -> WKWebView {
        let bridge = context.coordinator
        let cfg = WKWebViewConfiguration()
        cfg.setURLSchemeHandler(bridge.scheme, forURLScheme: "app")
        cfg.userContentController.addScriptMessageHandler(bridge, contentWorld: .page, name: "native")
        cfg.allowsInlineMediaPlayback = true

        let wv = WKWebView(frame: .zero, configuration: cfg)
        wv.uiDelegate = bridge
        wv.navigationDelegate = bridge
        wv.isOpaque = false
        wv.backgroundColor = UIColor(red: 16 / 255, green: 16 / 255, blue: 18 / 255, alpha: 1)
        wv.scrollView.backgroundColor = wv.backgroundColor
        wv.scrollView.contentInsetAdjustmentBehavior = .never
        wv.scrollView.bounces = false
        if #available(iOS 16.4, *) { wv.isInspectable = true }
        bridge.webView = wv
        wv.load(URLRequest(url: URL(string: "app://local/index.html")!))
        bridge.checkForUpdate(force: true)
        NotificationCenter.default.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak bridge] _ in
            bridge?.checkForUpdate()
        }
        return wv
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
