import SwiftUI

@main
struct LoveLetterApp: App {
    @StateObject private var browser = BrowserRouter()

    var body: some Scene {
        WindowGroup {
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
                .background(Color(red: 250 / 255, green: 249 / 255, blue: 245 / 255))
        }
    }
}
