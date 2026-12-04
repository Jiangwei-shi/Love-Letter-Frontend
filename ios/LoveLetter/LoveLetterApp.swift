import SwiftUI

private struct ThemedTabBar: ViewModifier {
    let background: Color

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 16.0, *) {
            content
                .toolbarBackground(background, for: .tabBar)
                .toolbarBackground(.visible, for: .tabBar)
        } else {
            content
        }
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
                            .modifier(ThemedTabBar(background: appBackground))
                            .tabItem {
                                Label(tab.title, systemImage: tab.symbol)
                            }
                            .tag(tab)
                    }
                }
                .tint(Color(red: 156 / 255, green: 64 / 255, blue: 80 / 255))
                .background(appBackground.ignoresSafeArea())
            }
        }
    }
}
