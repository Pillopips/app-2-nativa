import Foundation

/// Mira si hay una versión más nueva publicada (source.json del último release) para avisar dentro de la app.
@MainActor
final class UpdateChecker: ObservableObject {
    static let shared = UpdateChecker()
    @Published var newVersion: String?
    @Published var checkedOK = false        // la última comprobación llegó a GitHub
    @Published var downloadURL: URL?

    static let sourceURL = URL(string: "https://github.com/Pillopips/app-2-nativa/releases/download/ipa-nativa-latest/source.json")!

    func check() async {
        var req = URLRequest(url: Self.sourceURL)
        req.cachePolicy = .reloadIgnoringLocalCacheData
        req.timeoutInterval = 10
        guard let (data, _) = try? await URLSession.shared.data(for: req),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let app = (json["apps"] as? [[String: Any]])?.first,
              let ver = app["version"] as? String else { checkedOK = false; return }
        checkedOK = true
        if Self.isNewer(ver, than: AppInfo.version) {
            newVersion = ver
            if let u = app["downloadURL"] as? String { downloadURL = URL(string: u) }
        }
    }

    static func isNewer(_ a: String, than b: String) -> Bool {
        let x = a.split(separator: ".").map { Int($0) ?? 0 }, y = b.split(separator: ".").map { Int($0) ?? 0 }
        for i in 0..<max(x.count, y.count) {
            let p = i < x.count ? x[i] : 0, q = i < y.count ? y[i] : 0
            if p != q { return p > q }
        }
        return false
    }
}
