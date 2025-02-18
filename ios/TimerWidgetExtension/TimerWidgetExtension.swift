//
//  TimerWidgetExtension.swift
//  TimerWidgetExtension
//
//  Created by Rayyan Jafri on 18/02/2025.
//
import WidgetKit
import SwiftUI


struct Provider: TimelineProvider {
    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> Void) {
        print("Get snapshot does nothing")
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<SimpleEntry>) -> Void) {
        print("Get timeline does nothing")
    }
    
    typealias Entry = SimpleEntry
    
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(timeLeft: "00:10:00", timerName: "Test Timer")
    }
    
    func snapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        completion(SimpleEntry(timeLeft: "00:10:00", timerName: "Test Timer"))
    }
    
    func timeline(for context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        let timeLeft = "00:10:00"
        let timerName = "Test Timer"
        
        let entry = SimpleEntry(timeLeft: timeLeft, timerName: timerName)
        let timeline = Timeline(entries: [entry], policy: .atEnd)
        
        completion(timeline)
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date = Date()
    let timeLeft: String
    let timerName: String
}
struct TimerWidgetExtension: Widget {
    let kind: String = "TimerWidgetExtension"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            TimerWidgetExtensionEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Timer Widget")
        .description("Displays a countdown timer.")
    }
}

struct TimerWidgetExtensionEntryView: View {
    var entry: Provider.Entry

    var body: some View {
        VStack {
            Text("Name:")
                .font(.headline)
            Text(entry.timerName)
                .font(.subheadline)

            Text("Time Left:")
                .font(.headline)
            Text(entry.timeLeft)
                .font(.title)
                .bold()
        }
        .padding()
    }
}
