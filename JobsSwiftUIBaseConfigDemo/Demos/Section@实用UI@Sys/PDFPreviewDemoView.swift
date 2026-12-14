//
//  PDFPreviewDemoView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月26日，星期四.
//

import PDFKit
import SwiftUI

struct PDFPreviewDemoView: View {

    @ObservedObject private var preferences = AppPreferences.shared
    @State private var document: PDFDocument?
    @State private var showsLoadError = false

    var body: some View {
        Group {
            if let document {
                PDFDocumentView(document: document)
                    .accessibilityIdentifier("jobs.pdf.viewer")
            } else {
                Button(action: loadDocument) {
                    Text(AppText.text("点我加载PDF"))
                        .frame(minHeight: 36)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("jobs.pdf.load")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(Color(.systemBackground))
        .alert(AppText.text("无法加载 PDF"), isPresented: $showsLoadError) {
            Button(AppText.text("关闭"), role: .cancel) {}
        }
    }

    private func loadDocument() {
        guard let url = Bundle.main.url(forResource: "Terms of Use", withExtension: "pdf"),
              let pdf = PDFDocument(url: url),
              pdf.pageCount > 0 else {
            showsLoadError = true
            return
        }
        document = pdf
    }
}

private struct PDFDocumentView: UIViewRepresentable {

    let document: PDFDocument

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.displayMode = .singlePageContinuous
        view.displayDirection = .vertical
        view.autoScales = true
        view.backgroundColor = .secondarySystemBackground
        view.document = document
        return view
    }

    func updateUIView(_ view: PDFView, context: Context) {
        if view.document !== document {
            view.document = document
        }
    }
}
