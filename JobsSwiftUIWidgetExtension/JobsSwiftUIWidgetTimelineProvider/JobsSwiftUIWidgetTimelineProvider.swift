//
//  JobsSwiftUIWidgetTimelineProvider.swift
//  JobsSwiftUIWidgetExtension
//
//  Created by Jobs on 2026年11月23日，星期一.
//

import WidgetKit

struct JobsSwiftUIWidgetTimelineProvider: TimelineProvider {
    struct Entry: TimelineEntry {
        let date: Date
    }

    func placeholder(in context: Context) -> Entry {
        return Entry(date: .now)
    }

    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        completion(Entry(date: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        let now = Date.now
        let nextDay = Calendar.current.dateInterval(of: .day, for: now)?.end
            ?? now.addingTimeInterval(24 * 60 * 60)
        completion(Timeline(entries: [Entry(date: now)], policy: .after(nextDay)))
    }
}
