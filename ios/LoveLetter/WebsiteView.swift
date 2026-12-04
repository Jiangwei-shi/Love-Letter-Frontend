import SwiftUI
import WebKit

private let websiteHosts: Set<String> = ["www.yuanyuting.cc", "yuanyuting.cc"]

struct WebsiteView: UIViewRepresentable {
    let tab: AppTab
    let browser: BrowserRouter

    func makeCoordinator() -> Coordinator {
        Coordinator(tab: tab, browser: browser)
    }

    func makeUIView(context: Context) -> WKWebView {
        if let webView = browser.webView(for: tab) {
            webView.navigationDelegate = context.coordinator
            webView.uiDelegate = context.coordinator
            return webView
        }

        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.userContentController.addUserScript(
            WKUserScript(
                source: "document.documentElement.classList.add('ios-native-tabs');",
                injectionTime: .atDocumentStart,
                forMainFrameOnly: true
            )
        )

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 250 / 255, green: 249 / 255, blue: 245 / 255, alpha: 1)
        webView.scrollView.contentInsetAdjustmentBehavior = .automatic
        webView.scrollView.showsVerticalScrollIndicator = false
        webView.scrollView.showsHorizontalScrollIndicator = false
        browser.register(webView, for: tab)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        private let tab: AppTab
        private let browser: BrowserRouter

        init(tab: AppTab, browser: BrowserRouter) {
            self.tab = tab
            self.browser = browser
        }

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            guard navigationAction.targetFrame?.isMainFrame == true,
                  let url = navigationAction.request.url else {
                decisionHandler(.allow)
                return
            }

            if websiteHosts.contains(url.host?.lowercased() ?? "") && url.scheme == "https" {
                decisionHandler(browser.route(url, from: tab) ? .cancel : .allow)
            } else {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
            }
        }

        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            guard navigationAction.targetFrame == nil,
                  let url = navigationAction.request.url else { return nil }

            if websiteHosts.contains(url.host?.lowercased() ?? "") && url.scheme == "https" {
                if !browser.route(url, from: tab) {
                    webView.load(URLRequest(url: url))
                }
            } else {
                UIApplication.shared.open(url)
            }
            return nil
        }

        func webView(
            _ webView: WKWebView,
            runJavaScriptAlertPanelWithMessage message: String,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping () -> Void
        ) {
            let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "确定", style: .default) { _ in completionHandler() })
            if let rootViewController = webView.window?.rootViewController {
                rootViewController.present(alert, animated: true)
            } else {
                completionHandler()
            }
        }

        func webView(
            _ webView: WKWebView,
            runJavaScriptConfirmPanelWithMessage message: String,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping (Bool) -> Void
        ) {
            let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "取消", style: .cancel) { _ in completionHandler(false) })
            alert.addAction(UIAlertAction(title: "确定", style: .default) { _ in completionHandler(true) })
            if let rootViewController = webView.window?.rootViewController {
                rootViewController.present(alert, animated: true)
            } else {
                completionHandler(false)
            }
        }

        func webView(
            _ webView: WKWebView,
            didFailProvisionalNavigation navigation: WKNavigation!,
            withError error: Error
        ) {
            guard (error as NSError).code != NSURLErrorCancelled else { return }
            let alert = UIAlertController(title: "页面无法打开", message: "请检查网络连接后重试。", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "重试", style: .default) { _ in
                webView.load(URLRequest(url: webView.url ?? self.tab.url))
            })
            webView.window?.rootViewController?.present(alert, animated: true)
        }
    }
}
