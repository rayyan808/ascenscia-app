//
//  LiveActivityManager.swift
//  Runner
//
//  Created by Rayyan Jafri on 18/02/2025.
//

import Foundation
import ActivityKit

@available(iOS 16.1, *)
class LiveActivityManager {
    static let shared = LiveActivityManager()
    
    private var activeTimers: [String: String] = [:]
    
    func startTimerActivity(result: FlutterResult, timerName: String, timeLeft: String) {
        let attributes = TimerWidgetExtensionAttributes(timerName: timerName)
        let state = TimerWidgetExtensionAttributes.ContentState(timeLeft: timeLeft)
        
        do {
            let activity = try Activity<TimerWidgetExtensionAttributes>.request(
                attributes: attributes,
                contentState: state,
                pushType: nil
            )
            print("Timer \(timerName) started with Live Activity started with ID: \(activity.id)")
            activeTimers[timerName] = activity.id
        } catch {
            print("Failed to start Live Activity: \(error)")
            result(nil)
        }
    }
    
    func updateTimerActivity(timerName: String, timeLeft: String) {
        Task {
            
            if let activity = Activity<TimerWidgetExtensionAttributes>.activities.first(where: { $0.id == activeTimers[timerName] }) {
                let newState = TimerWidgetExtensionAttributes.ContentState(timeLeft: timeLeft)
                await activity.update(using: newState)
            }
        }
    }
    
    func stopTimerActivity(timerName: String) {
        if let activity = Activity<TimerWidgetExtensionAttributes>.activities.first(where: { $0.id == activeTimers[timerName] }) {
            
            Task {
                await activity.end(dismissalPolicy: .immediate)
                activeTimers.removeValue(forKey: timerName)
                print("Live Activity for \(timerName) ended")
            }
        } else {
            print("Couldn't find a live activity for timer \(timerName)")
        }
    }
}
