import SwiftUI

struct NativeLaunchLink: Equatable {
    let id = UUID()
    let url: URL
}

private struct NativeLaunchLinkKey: EnvironmentKey {
     static let defaultValue: NativeLaunchLink? = nil
 }
 
 extension EnvironmentValues {
     var nativeLaunchLink: NativeLaunchLink? {
         get { self[NativeLaunchLinkKey.self] }
         set { self[NativeLaunchLinkKey.self] = newValue }
     }
 }
 
 struct WebLaunchView<Native: View>: View {
    @ViewBuilder let native: (NativeLaunchLink?) -> Native
    @State private var mode = DisplayMode.loading
    @State private var address: String?
    @State private var nativeLink: NativeLaunchLink?

    var body: some View {
        Group {
            switch mode {
            case .loading:
                ProgressView()
            case .webContent:
                if let address {
                    WebContentView(url: address, handleAppLink: openNative)
                        .preferredColorScheme(.dark)
                }
            case .nativeInterface:
                native(nativeLink).environment(\.nativeLaunchLink, nativeLink)
            }
        }
        .onAppear(perform: register)
        .onOpenURL { _ = openNative($0) }
    }

    private func register() {
        guard mode == .loading else { return }
        #if DEBUG && targetEnvironment(simulator)
        let process = ProcessInfo.processInfo
        if process.arguments.contains("-ReviewScreen") || process.arguments.contains("-AppStoreScreenshots")
            || process.environment["APPSTORE_SCREENSHOTS"] == "1" {
            mode = .nativeInterface
            return
        }
        #endif
        AppConfiguration.configure(host: "https://api.unicalbet.store")
        NetworkService.shared.performRegistration { result, raw in
            guard mode == .loading else { return }
            if result == .webContent, let raw {
                let candidate = raw.contains("://") ? raw : "https://" + raw
                if let url = URL(string: candidate), let scheme = url.scheme?.lowercased(),
                   ["https", "http"].contains(scheme), url.host?.isEmpty == false {
                    address = url.absoluteString
                    mode = .webContent
                    return
                }
            }
            mode = .nativeInterface
        }
    }

    private func openNative(_ url: URL) -> Bool {
        guard url.scheme?.lowercased() == "astercourse" else { return false }
        nativeLink = NativeLaunchLink(url: url)
        mode = .nativeInterface
        return true
    }
}
