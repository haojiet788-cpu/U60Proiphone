import SwiftUI
import WebKit

/// WKWebView 封装：持久化 Cookie/登录状态、下拉刷新、加载失败回调。
struct WebView: UIViewRepresentable {
    let url: URL
    @Binding var canGoBack: Bool
    @Binding var isLoading: Bool
    @Binding var loadFailed: Bool
    /// 外部触发的动作（后退/刷新/回首页），用计数器变化来触发。
    @Binding var action: WebAction?

    enum WebAction {
        case back, reload, home
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        // 持久化数据存储：Cookie、localStorage 等登录状态重启 App 后保留
        config.websiteDataStore = .default()
        config.allowsInlineMediaPlayback = true

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true

        // 下拉刷新
        let refresh = UIRefreshControl()
        refresh.addTarget(context.coordinator,
                          action: #selector(Coordinator.pullToRefresh(_:)),
                          for: .valueChanged)
        webView.scrollView.refreshControl = refresh
        context.coordinator.webView = webView

        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        context.coordinator.parent = self
        if let action = action {
            switch action {
            case .back:
                if webView.canGoBack { webView.goBack() }
            case .reload:
                loadFailed = false
                if webView.url == nil {
                    webView.load(URLRequest(url: url))
                } else {
                    webView.reload()
                }
            case .home:
                loadFailed = false
                webView.load(URLRequest(url: url))
            }
            DispatchQueue.main.async { self.action = nil }
        }
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        var parent: WebView
        weak var webView: WKWebView?

        init(_ parent: WebView) {
            self.parent = parent
        }

        @objc func pullToRefresh(_ sender: UIRefreshControl) {
            parent.loadFailed = false
            if let webView = webView, webView.url != nil {
                webView.reload()
            } else {
                webView?.load(URLRequest(url: parent.url))
            }
            sender.endRefreshing()
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            parent.isLoading = true
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.isLoading = false
            parent.loadFailed = false
            parent.canGoBack = webView.canGoBack
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            parent.isLoading = false
            parent.canGoBack = webView.canGoBack
            // 用户主动取消（如快速连续刷新）不算失败
            if (error as NSError).code != NSURLErrorCancelled {
                parent.loadFailed = true
            }
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            parent.isLoading = false
            parent.canGoBack = webView.canGoBack
            if (error as NSError).code != NSURLErrorCancelled {
                parent.loadFailed = true
            }
        }
    }
}
