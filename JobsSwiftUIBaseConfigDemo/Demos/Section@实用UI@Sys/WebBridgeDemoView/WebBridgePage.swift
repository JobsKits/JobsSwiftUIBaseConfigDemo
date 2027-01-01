//
//  WebBridgePage.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年12月31日，星期四.
//

import WebKit
import SwiftUI
import JobsSwiftDSL

struct WebBridgePage: UIViewRepresentable {

    @Environment(\.colorScheme) private var scheme
    let session: WebBridgeSession
    let language: String

    func makeCoordinator() -> WebBridgeSession {
        session
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration.make { config in
            config.byWebsiteDataStore(.nonPersistent())
            config.userContentController.byAddHandlerWithReply(session,
                                                              name: WebBridgeSession.channel,
                                                              in: .page)
                .byAddUserScript(source: Self.script,
                                 forMainFrameOnly: true,
                                 in: .page)
        }
        let view = WKWebView.make(configuration: configuration).byNavigationDelegate(session)
        session.attach(view)
        return view
    }

    func updateUIView(
        _ view: WKWebView,
        context: Context
    ) {
        session.update(language: language,
                       dark: scheme == .dark)
    }

    static func dismantleUIView(
        _ view: WKWebView,
        coordinator: WebBridgeSession
    ) {
        coordinator.detach(view)
        view.byNavigationDelegate(nil)
            .byStopLoading()
        view.configuration.userContentController.byRemoveHandler(named: WebBridgeSession.channel,
                                                               in: .page)
            .byRemoveAllUserScripts()
    }

    static let html = """
    <!doctype html>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; base-uri 'none'; form-action 'none'">
    <style>
        :root { color-scheme: light dark; --fill: #1057a2; --ink: white; }
        :root.dark { --fill: #a7d0ff; --ink: #082848; }
        body { margin: 16px; font: -apple-system-body; color: CanvasText; background: Canvas; }
        output { display: block; white-space: pre-wrap; overflow-wrap: anywhere; margin-bottom: 16px; }
        button { font: -apple-system-headline; color: var(--ink); background: var(--fill);
                 width: 100%; min-height: 48px; border: 0; border-radius: 12px; padding: 10px; }
        button:disabled { background: #555e68; color: white; }
        button:active { filter: brightness(.85); }
    </style>
    <output aria-live="polite"></output>
    <button id="reply" type="button" disabled></button>
    """

    /// 网页只操作本地节点，消息和翻译始终作为数据传入。
    private static let script = """
    (() => {
        const output = document.querySelector("output")
        const button = document.getElementById("reply")
        let current
        let label
        let count = 0
        const renderButton = () => {
            button.textContent = count ? label + " ✓ " + count : label
        }
        window.configure = options => {
            document.documentElement.lang = options.language
            document.documentElement.classList.toggle("dark", options.dark)
            document.documentElement.style.colorScheme = options.dark ? "dark" : "light"
            label = options.label
            renderButton()
            if (!current) output.textContent = options.waiting
            return true
        }
        window.receive = (id, text) => {
            current = { type: "reply", id, text }
            count = 0
            output.textContent = "#" + id + " · " + text
            button.disabled = false
            renderButton()
            return id
        }
        button.onclick = async () => {
            const item = current
            button.disabled = true
            try {
                const result = await window.webkit.messageHandlers.\(WebBridgeSession.channel).postMessage(item)
                if (item === current) {
                    count = result
                    renderButton()
                }
            } catch {
                if (item === current) button.textContent = label + " !"
            } finally {
                if (item === current) button.disabled = false
            }
        }
    })()
    """
}
