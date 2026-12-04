import SwiftUI
import UIKit

@main
struct LoveLetterApp: App {
    @StateObject private var browser = BrowserRouter()
    private let appBackground = Color(red: 250 / 255, green: 249 / 255, blue: 245 / 255)

    init() {
        let background = UIColor(red: 250 / 255, green: 249 / 255, blue: 245 / 255, alpha: 1)
        let tabBar = UITabBarAppearance()
        tabBar.configureWithOpaqueBackground()
        tabBar.backgroundColor = background
        tabBar.shadowColor = .clear
        UITabBar.appearance().standardAppearance = tabBar
        UITabBar.appearance().scrollEdgeAppearance = tabBar
        UITabBar.appearance().backgroundColor = background
    }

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
                .background(appBackground)
            }
        }
    }
}
