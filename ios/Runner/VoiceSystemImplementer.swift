//
//  VoiceSystemImplementer.swift
//  Runner
//
//  Created by Rayyan Jafri on 09/05/2024.
//

import Foundation
protocol VoiceSystemImplementer {
    func handleIntentRecognized(intentID: String, number: Int?, secondNumber: Int?)
    func speakText(inputText: String)
}
