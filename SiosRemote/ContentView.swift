import SwiftUI
import WebKit

struct ContentView: View {
    private let targetURL = URL(string: "http://192.168.17.1")!
    @State private var webView = WKWebView()
    @State private var isLoading = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 16) {
                Button(action: { if webView.canGoBack { webView.goBack() } }) {
                    Image(systemName: "chevron.backward")
                }
                Button(action: { if webView.canGoForward { webView.goForward() } }) {
                    Image(systemName: "chevron.forward")
                }
                Spacer()
                Text("Sios 远程管理")
                    .font(.headline)
                Spacer()
                Button(action: { webView.reload() }) {
                    Image(systemName: "arrow.clockwise")
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
            .background(Color(UIColor.secondarySystemBackground))

            WebViewContainer(webView: webView, url: targetURL, isLoading: $isLoading)
        }
    }
}

struct WebViewContainer: UIViewRepresentable {
    let webView: WKWebView
    let url: URL
    @Binding var isLoading: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = webView.configuration
        config.allowsInlineMediaPlayback = true
        webView.navigationDelegate = context.coordinator
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: WebViewContainer
        init(_ parent: WebViewContainer) { self.parent = parent }
        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            parent.isLoading = true
        }
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.isLoading = false
        }
    }
}
