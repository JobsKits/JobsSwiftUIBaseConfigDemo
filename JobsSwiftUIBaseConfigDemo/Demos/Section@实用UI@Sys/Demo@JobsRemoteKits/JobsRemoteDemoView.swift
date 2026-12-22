//
//  JobsRemoteDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年12月20日，星期日.
//

import WebKit
import SwiftUI
import JobsSwiftDSL  // 复用 Swift 工程的 WebKit 配置

struct JobsRemoteDemoView: UIViewRepresentable {

    func makeUIView(context: Context) -> WKWebView {
        let view = WKWebView.make(configuration: WKWebViewConfiguration().byWebsiteDataStore(.nonPersistent()))
        guard let file = Bundle.main.url(forResource: "JobsRemoteKitsDemo",
                                         withExtension: "html") else {
            view.loadHTMLString("<h1>JobsRemoteKitsDemo.html ?</h1>",
                                baseURL: nil)
            return view
        }
        return view.byLoadFileURL(file,
                                  allowingReadAccessTo: file)
    }

    func updateUIView(
        _ uiView: WKWebView,
        context: Context
    ) {
        // 主题或字体变化时保留正在进行的练习。
    }

    static func dismantleUIView(
        _ uiView: WKWebView,
        coordinator: ()
    ) {
        uiView.jobsEval("document.getElementById('stop')?.click()")
        uiView.byStopLoading()
    }
}
