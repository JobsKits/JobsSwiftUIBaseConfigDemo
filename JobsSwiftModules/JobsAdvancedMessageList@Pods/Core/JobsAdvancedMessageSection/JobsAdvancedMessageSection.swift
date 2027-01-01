//
//  JobsAdvancedMessageSection.swift
//  JobsAdvancedMessageList
//
//  Created by Jobs on 2026年11月29日，星期日.
//

public struct JobsAdvancedMessageSection {
    public let id: String
    public let title: String?
    public let items: [JobsAdvancedMessageItem]

    public init(id: String, title: String? = nil, items: [JobsAdvancedMessageItem]) {
        self.id = id
        self.title = title
        self.items = items
    }
}
