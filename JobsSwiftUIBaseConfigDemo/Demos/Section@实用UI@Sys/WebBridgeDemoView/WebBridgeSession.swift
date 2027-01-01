//
//  WebBridgeSession.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年12月31日，星期四.
//

import WebKit
import Combine

@MainActor
final class WebBridgeSession: NSObject,
                              ObservableObject,
                              WKNavigationDelegate,
                              WKScriptMessageHandlerWithReply {

    enum Phase { case loading, ready, sending, failed }

    static let channel = "jobsWebBridge"
    static let limit = 200
    private static let origin = URL(string: "https://jobs-bridge.invalid/")!

    @Published private(set) var phase = Phase.loading
    @Published private(set) var receipt: String?
    @Published private(set) var response: String?

    private weak var page: WKWebView?
    private var navigation: WKNavigation?
    private var allowInitialLoad = false
    private var appearance: [String: String] = [:]
    private var serial = 0
    private var sentText = ""
    private var replies = 0
    private var timeout: Task<Void, Never>?

    func attach(_ view: WKWebView) {
        page = view
        load()
    }

    func detach(_ view: WKWebView) {
        guard page === view else {
            return
        }
        page = nil
        navigation = nil
        allowInitialLoad = false
        timeout?.cancel()
    }

    func reload() {
        phase = .loading
        response = nil
        receipt = nil
        sentText = ""
        load()
    }

    private func load() {
        allowInitialLoad = true
        navigation = page?.loadHTMLString(WebBridgePage.html,
                                          baseURL: Self.origin)
        startTimeout()
    }

    private func startTimeout() {
        timeout?.cancel()
        timeout = Task { [weak self] in
            try? await Task.sleep(for: .seconds(10))
            guard !Task.isCancelled, let self,
                  self.phase == .loading || self.phase == .sending else {
                return
            }
            self.phase = .failed
        }
    }

    func update(
        language: String,
        dark: Bool
    ) {
        let options = ["language": language,
                       "dark": dark ? "1" : "0",
                       "label": AppText.text("回传给 SwiftUI"),
                       "waiting": AppText.text("等待操作")]
        guard appearance != options else {
            return
        }
        appearance = options
        if phase == .ready || phase == .sending {
            configurePage()
        }
    }

    private func configurePage() {
        guard let page, page.url == Self.origin else {
            phase = .failed
            return
        }
        page.callAsyncJavaScript("return window.configure({ ...options, dark: options.dark === '1' })",
                                 arguments: ["options": appearance],
                                 in: nil,
                                 in: .page) { [weak self, weak page, weak navigation] result in
            guard let self, let page, self.page === page,
                  let navigation, self.navigation === navigation else {
                return
            }
            guard let success = try? result.get() as? Bool, success else {
                self.phase = .failed
                return
            }
            if self.phase == .loading {
                self.timeout?.cancel()
                self.phase = .ready
            }
        }
    }

    func canSend(_ text: String) -> Bool {
        phase == .ready &&
            text.utf16.count <= Self.limit &&
            !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func send(_ text: String) {
        guard canSend(text), let page, page.url == Self.origin else {
            return
        }
        serial += 1
        let id = String(serial)
        phase = .sending
        startTimeout()
        response = nil
        replies = 0
        /// 参数交给 WebKit 编码，带引号或 HTML 标签的内容只显示为文本。
        page.callAsyncJavaScript("return window.receive(id, text)",
                                 arguments: ["id": id, "text": text],
                                 in: nil,
                                 in: .page) { [weak self, weak page] result in
            guard let self, let page, self.page === page,
                  self.phase == .sending, String(self.serial) == id else {
                return
            }
            guard let reply = try? result.get() as? String, reply == id else {
                self.phase = .failed
                return
            }
            self.sentText = text
            self.receipt = "JavaScript #\(reply)"
            self.timeout?.cancel()
            self.phase = .ready
        }
    }

    func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage,
        replyHandler: @escaping @MainActor (Any?, String?) -> Void
    ) {
        let origin = message.frameInfo.securityOrigin
        guard let page, message.webView === page,
              message.name == Self.channel, message.frameInfo.isMainFrame,
              page.url == Self.origin, origin.protocol == Self.origin.scheme,
              origin.host == Self.origin.host, origin.port == 0,
              phase == .ready, !sentText.isEmpty,
              let body = message.body as? [String: String], body.count == 3,
              body["type"] == "reply", body["id"] == String(serial),
              body["text"] == sentText else {
            replyHandler(nil,
                         "Invalid reply")
            return
        }
        replies += 1
        response = "#\(serial) · ×\(replies)\n\(sentText)"
        replyHandler(replies,
                     nil)
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor action: WKNavigationAction,
        decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void
    ) {
        /// 仅放行由宿主发起的一次本地文档加载，禁止链接、子框架和新窗口。
        guard page === webView, allowInitialLoad, action.targetFrame?.isMainFrame == true,
              action.navigationType == .other, action.request.url == Self.origin else {
            decisionHandler(.cancel)
            return
        }
        allowInitialLoad = false
        decisionHandler(.allow)
    }

    func webView(
        _ webView: WKWebView,
        didFinish navigation: WKNavigation!
    ) {
        guard page === webView, self.navigation === navigation else {
            return
        }
        configurePage()
    }

    func webView(
        _ webView: WKWebView,
        didFail navigation: WKNavigation!,
        withError error: Error
    ) {
        if page === webView, self.navigation === navigation {
            phase = .failed
        }
    }

    func webView(
        _ webView: WKWebView,
        didFailProvisionalNavigation navigation: WKNavigation!,
        withError error: Error
    ) {
        if page === webView, self.navigation === navigation {
            phase = .failed
        }
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        if page === webView {
            phase = .failed
        }
    }
}
