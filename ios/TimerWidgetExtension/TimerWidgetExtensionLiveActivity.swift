//
//  TimerWidgetExtensionLiveActivity.swift
//  TimerWidgetExtension
//
//  Created by Rayyan Jafri on 18/02/2025.
//

import ActivityKit
import WidgetKit
import SwiftUI

import ActivityKit

struct TimerWidgetExtensionAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var timeLeft: String
    }

    var timerName: String
}


struct TimerWidgetExtensionLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TimerWidgetExtensionAttributes.self) { context in
            VStack {
                Text(context.attributes.timerName)
                    .font(.headline)
                Text(context.state.timeLeft)
                    .font(.largeTitle)
                    .monospacedDigit()
            }
            .activityBackgroundTint(.black)
            .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.center) {
                    VStack {
                        Text(context.attributes.timerName)
                            .font(.headline)
                        Text(context.state.timeLeft)
                            .font(.title2)
                            .monospacedDigit()
                    }
                }
            } compactLeading: {
                Text("⏱")
            } compactTrailing: {
                Text(context.state.timeLeft)
                    .monospacedDigit()
            } minimal: {
                Text("⏱")
            }
        }
    }
}


extension TimerWidgetExtensionAttributes {
    fileprivate static var preview: TimerWidgetExtensionAttributes {
        TimerWidgetExtensionAttributes(timerName: "World")
    }
}

extension TimerWidgetExtensionAttributes.ContentState {
    fileprivate static var state: TimerWidgetExtensionAttributes.ContentState {
        TimerWidgetExtensionAttributes.ContentState(timeLeft: "hh:mm:ss")
     }
     
}

#Preview("Notification", as: .content, using: TimerWidgetExtensionAttributes.preview) {
   TimerWidgetExtensionLiveActivity()
} contentStates: {
    TimerWidgetExtensionAttributes.ContentState.state
}
