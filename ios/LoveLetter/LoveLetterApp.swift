import SwiftUI

private struct ExtendedAppBackground: ViewModifier {
    let color: Color

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.background {
                color.backgroundExtensionEffect()
            }
        } else {
            content.background(color)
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
                            .modifier(ExtendedAppBackground(color: appBackground))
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
