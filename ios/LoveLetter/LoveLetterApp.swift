import SwiftUI
import UIKit

private func applyBackground(to controller: UIViewController, color: UIColor) {
    controller.view.backgroundColor = color
    for child in controller.children {
        applyBackground(to: child, color: color)
    }
}

@main
struct LoveLetterApp: App {
    @StateObject private var browser = BrowserRouter()
    private let appBackground = Color(red: 250 / 255, green: 249 / 255, blue: 245 / 255)

    var body: some Scene {
        WindowGroup {
            ZStack {
                appBackground.ignoresSafeArea()

                TabView(selection: $browser.selectedTab) {
                    ForEach(AppTab.allCases, id: \.self) { tab in
                        WebsiteView(tab: tab, browser: browser)
                            .tabItem {
                                Label(tab.title, systemImage: tab.symbol)
                            }
                            .tag(tab)
                    }
                }
                .tint(Color(red: 156 / 255, green: 64 / 255, blue: 80 / 255))
                .background(appBackground.ignoresSafeArea())
            }
            .onAppear {
                let background = UIColor(red: 250 / 255, green: 249 / 255, blue: 245 / 255, alpha: 1)
                for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
                    for window in scene.windows {
                        window.backgroundColor = background
                        if let root = window.rootViewController {
                            applyBackground(to: root, color: background)
                        }
                    }
                }
            }
        }
    }
}
