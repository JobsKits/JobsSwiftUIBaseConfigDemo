//
//  JobsSwiftUISearcher.swift
//  JobsSwiftUISearcher
//
//  Created by Jobs on 2026年11月24日，星期二.
//

import Foundation
import SwiftUI

/// Hosts supply the result data, labels and selection action.
public struct JobsSwiftUISearcher<Result: Identifiable, ResultRow: View>: View {

    @AppStorage private var historyData: Data
    @State private var input = ""
    @State private var didFocusOnEntry = false
    @State private var showsClearConfirmation = false
    @FocusState private var inputFocused: Bool
    @Environment(\.locale) private var locale

    private let labels: JobsSwiftUISearcherLabels
    private let maxHistoryCount: Int
    private let identifier: String
    private let results: (JobsSwiftUISearchQuery) -> [Result]
    private let onSelection: (Result) -> Void
    private let resultRow: (Result, JobsSwiftUISearchQuery) -> ResultRow

    public init(
        labels: JobsSwiftUISearcherLabels,
        historyKey: String,
        maxHistoryCount: Int = 20,
        accessibilityIdentifier: String = "jobs.searcher",
        results: @escaping (JobsSwiftUISearchQuery) -> [Result],
        onSelection: @escaping (Result) -> Void,
        @ViewBuilder resultRow: @escaping (Result, JobsSwiftUISearchQuery) -> ResultRow
    ) {
        _historyData = AppStorage(wrappedValue: Data(), historyKey)
        self.labels = labels
        self.maxHistoryCount = max(1, maxHistoryCount)
        identifier = accessibilityIdentifier
        self.results = results
        self.onSelection = onSelection
        self.resultRow = resultRow
    }

    public var body: some View {
        let query = JobsSwiftUISearchQuery(input, locale: locale)
        VStack(spacing: 0) {
            searchField
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            if query.isEmpty {
                historyView
            } else {
                resultsView(query)
            }
        }
        .background(.background)
        .accessibilityHidden(showsClearConfirmation)
        .overlay {
            if showsClearConfirmation {
                clearHistoryConfirmation
            }
        }
        .task {
            guard !didFocusOnEntry else {
                return
            }
            await Task.yield()
            guard !Task.isCancelled else {
                return
            }
            didFocusOnEntry = true
            inputFocused = true
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color.primary.opacity(0.72))
                .accessibilityHidden(true)
            TextField(
                labels.placeholder,
                text: $input,
                prompt: Text(labels.placeholder).foregroundStyle(Color.primary.opacity(0.72))
            )
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .submitLabel(.search)
            .focused($inputFocused)
            .accessibilityIdentifier("\(identifier).field")
            .onSubmit {
                remember(JobsSwiftUISearchQuery(input, locale: locale))
                inputFocused = false
            }
            if !input.isEmpty {
                Button(action: clearQuery) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.primary.opacity(0.72))
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(labels.clearQuery)
                .accessibilityIdentifier("\(identifier).clear")
            }
        }
        .padding(.leading, 14)
        .padding(.trailing, input.isEmpty ? 14 : 0)
        .frame(minHeight: 48)
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 14))
    }

    private var historyView: some View {
        let history = historyItems
        return Group {
            if history.isEmpty {
                ContentUnavailableView(labels.emptyHistory, systemImage: "magnifyingglass")
            } else {
                List {
                    Section {
                        ForEach(Array(history.enumerated()), id: \.element) { index, item in
                            historyRow(item, index: index)
                                .swipeActions {
                                    Button(labels.deleteHistoryItem, systemImage: "trash", role: .destructive) {
                                        saveHistory(historyItems.filter { $0 != item })
                                    }
                                }
                        }
                    } header: {
                        HStack {
                            Text(labels.history)
                            Spacer()
                            Button {
                                inputFocused = false
                                showsClearConfirmation = true
                            } label: {
                                Image(systemName: "trash")
                                    .frame(width: 44, height: 44)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(labels.clearHistory)
                            .accessibilityIdentifier("\(identifier).history.clear")
                        }
                        .textCase(nil)
                    }
                }
                .listStyle(.insetGrouped)
                .scrollDismissesKeyboard(.interactively)
            }
        }
        .accessibilityIdentifier("\(identifier).history")
    }

    private func historyRow(_ item: String, index: Int) -> some View {
        HStack(spacing: 12) {
            Button {
                input = item
                remember(JobsSwiftUISearchQuery(item, locale: locale))
                inputFocused = false
            } label: {
                Label(item, systemImage: "clock.arrow.circlepath")
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Button(role: .destructive) {
                saveHistory(historyItems.filter { $0 != item })
            } label: {
                Image(systemName: "trash")
                    .font(.subheadline)
                    .foregroundStyle(Color(uiColor: .systemRed))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("\(labels.deleteHistoryItem) \(item)"))
            .accessibilityIdentifier("\(identifier).history.delete.\(index)")
        }
    }

    private var clearHistoryConfirmation: some View {
        ZStack {
            Color.black.opacity(0.36)
                .ignoresSafeArea()
                .accessibilityHidden(true)
                .onTapGesture { showsClearConfirmation = false }
            VStack(spacing: 0) {
                Text(labels.clearHistory)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .padding([.horizontal, .top], 20)
                    .padding(.bottom, 16)
                Divider()
                HStack(spacing: 0) {
                    Button(role: .destructive) {
                        saveHistory([])
                        showsClearConfirmation = false
                    } label: {
                        Text(labels.clearHistoryAction)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .contentShape(Rectangle())
                            .foregroundStyle(Color(uiColor: .systemRed))
                    }
                    .accessibilityIdentifier("\(identifier).history.confirmClear")
                    Divider().frame(height: 48)
                    Button {
                        showsClearConfirmation = false
                    } label: {
                        Text(labels.cancelClearHistory)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .contentShape(Rectangle())
                    }
                    .accessibilityIdentifier("\(identifier).history.cancelClear")
                }
                .buttonStyle(.plain)
            }
            .background(.background, in: RoundedRectangle(cornerRadius: 14))
            .frame(maxWidth: 340)
            .padding(.horizontal, 24)
            .accessibilityElement(children: .contain)
            .accessibilityAction(.escape) { showsClearConfirmation = false }
        }
    }

    @ViewBuilder
    private func resultsView(_ query: JobsSwiftUISearchQuery) -> some View {
        let matches = results(query)
        if matches.isEmpty {
            ContentUnavailableView {
                Label(labels.noResults, systemImage: "magnifyingglass")
            } description: {
                Text(labels.noResultsDescription)
            } actions: {
                Button(labels.clearQuery, action: clearQuery)
            }
            .accessibilityIdentifier("\(identifier).noResults")
        } else {
            List(matches) { result in
                Button {
                    remember(query)
                    inputFocused = false
                    onSelection(result)
                } label: {
                    HStack {
                        resultRow(result, query)
                        Spacer(minLength: 8)
                        Image(systemName: "chevron.right")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Color.primary.opacity(0.72))
                            .accessibilityHidden(true)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("\(identifier).result.\(result.id)")
            }
            .listStyle(.insetGrouped)
            .scrollDismissesKeyboard(.interactively)
            .accessibilityIdentifier("\(identifier).results")
        }
    }

    private func clearQuery() {
        input = ""
        inputFocused = true
    }

    private var historyItems: [String] {
        guard !historyData.isEmpty,
              let entries = try? PropertyListSerialization.propertyList(from: historyData, options: [], format: nil),
              let history = entries as? [String] else {
            return []
        }
        return history
    }

    private func remember(_ query: JobsSwiftUISearchQuery) {
        guard !query.isEmpty else {
            return
        }
        let remaining = historyItems.filter {
            $0.compare(query.text, options: .caseInsensitive, locale: locale) != .orderedSame
        }
        saveHistory(Array(([query.text] + remaining).prefix(maxHistoryCount)))
    }

    private func saveHistory(_ history: [String]) {
        guard let data = try? PropertyListSerialization.data(fromPropertyList: history, format: .binary, options: 0) else {
            return
        }
        historyData = data
    }
}
