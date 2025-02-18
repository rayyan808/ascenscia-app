//
//  TimerWidgetExtensionBundle.swift
//  TimerWidgetExtension
//
//  Created by Rayyan Jafri on 18/02/2025.
//

import WidgetKit
import SwiftUI

@main
struct TimerWidgetExtensionBundle: WidgetBundle {
    var body: some Widget {
        TimerWidgetExtension()
        TimerWidgetExtensionLiveActivity()
    }
}
