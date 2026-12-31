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

        // 针对旧 iOS 内核的弹窗/毛玻璃/叠层错位修复
        let cssFix = """
        (function() {
            var style = document.createElement('style');
            style.id = 'ios-legacy-fix';
            style.innerHTML = `
                * {
                    -webkit-backdrop-filter: none !important;
                    backdrop-filter: none !important;
                    box-sizing: border-box !important;
                }
                select, option {
                    background-color: #ffffff !important;
                    color: #111111 !important;
                }
                [role="dialog"], .modal, .dialog, .popup, .popover, .sheet {
                    position: fixed !important;
                    top: 50% !important;
                    left: 50% !important;
                    transform: translate(-50%, -50%) !important;
                    max-width: 92vw !important;
                    max-height: 82vh !important;
                    overflow: auto !important;
                    z-index: 99999 !important;
                    background: #f5f5f7 !important;
                    color: #111111 !important;
                    opacity: 1 !important;
                }
            `;
            (document.head || document.documentElement).appendChild(style);
        })();
        """
        let script = WKUserScript(source: cssFix, injectionTime: .atDocumentEnd, forMainFrameOnly: false)
        config.userContentController.removeAllUserScripts()
        config.userContentController.addUserScript(script)

        webView.navigationDelegate = context.coordinator
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: WebViewContainer
        init(_ parent: WebViewContainer) { self.parent = parent }
        func webView(_ webView: WKNavigation!, didStartProvisionalNavigation navigation: WKNavigation!) {
            parent.isLoading = true
        }
        func webView(_ webView: WKNavigation!, didFinish navigation: WKNavigation!) {
            parent.isLoading = false
        }
    }
}
