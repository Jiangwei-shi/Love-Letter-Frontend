import SwiftUI
import WebKit

enum AppTab: Int, CaseIterable, Hashable {
    case home
    case timeline
    case posts
    case about
    case account

    var title: String {
        switch self {
        case .home: return "首页"
        case .timeline: return "时间线"
        case .posts: return "生活记录"
        case .about: return "关于我们"
        case .account: return "我的"
        }
    }

    var symbol: String {
        switch self {
        case .home: return "house"
        case .timeline: return "clock"
        case .posts: return "photo"
        case .about: return "heart"
        case .account: return "person.crop.circle"
        }
    }

    var url: URL {
        let path: String
        switch self {
        case .home: path = "/"
        case .timeline: path = "/timeline"
        case .posts: path = "/posts"
        case .about: path = "/about"
        case .account: path = "/admin"
        }
        return URL(string: "https://www.yuanyuting.cc\(path)")!
    }

    static func destination(for url: URL) -> AppTab? {
        let path = url.path
        if path == "/" { return .home }
        if path == "/timeline" || path.hasPrefix("/timeline/") { return .timeline }
        if path == "/posts" || path.hasPrefix("/posts/") { return .posts }
        if path == "/about" || path.hasPrefix("/about/") { return .about }
        if path == "/login" || path == "/admin" || path.hasPrefix("/admin/") { return .account }
        return nil
    }
}

@MainActor
final class BrowserRouter: ObservableObject {
    @Published var selectedTab: AppTab = .home

    private var webViews: [AppTab: WKWebView] = [:]
    private var pendingURLs: [AppTab: URL] = [:]

    func webView(for tab: AppTab) -> WKWebView? {
        webViews[tab]
    }

    func register(_ webView: WKWebView, for tab: AppTab) {
        webViews[tab] = webView
        webView.load(URLRequest(url: pendingURLs.removeValue(forKey: tab) ?? tab.url))
    }

    @discardableResult
    func route(_ url: URL, from currentTab: AppTab) -> Bool {
        guard let destination = AppTab.destination(for: url), destination != currentTab else {
            return false
        }

        if let webView = webViews[destination] {
            webView.load(URLRequest(url: url))
        } else {
            pendingURLs[destination] = url
        }
        selectedTab = destination
        return true
    }
}
