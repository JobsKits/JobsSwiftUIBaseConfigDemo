//
//  JobsSwiftUISearcherLabels.swift
//  JobsSwiftUISearcher
//
//  Created by Jobs on 2026年11月24日，星期二.
//

public struct JobsSwiftUISearcherLabels {

    let placeholder: String
    let history: String
    let emptyHistory: String
    let clearHistory: String
    let deleteHistoryItem: String
    let noResults: String
    let noResultsDescription: String
    let clearQuery: String
    let clearHistoryAction: String
    let cancelClearHistory: String

    public init(
        placeholder: String,
        history: String,
        emptyHistory: String,
        clearHistory: String,
        deleteHistoryItem: String,
        noResults: String,
        noResultsDescription: String,
        clearQuery: String,
        clearHistoryAction: String = "Clear",
        cancelClearHistory: String = "Cancel"
    ) {
        self.placeholder = placeholder
        self.history = history
        self.emptyHistory = emptyHistory
        self.clearHistory = clearHistory
        self.deleteHistoryItem = deleteHistoryItem
        self.noResults = noResults
        self.noResultsDescription = noResultsDescription
        self.clearQuery = clearQuery
        self.clearHistoryAction = clearHistoryAction
        self.cancelClearHistory = cancelClearHistory
    }
}
