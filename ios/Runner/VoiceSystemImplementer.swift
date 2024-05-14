//
//  VoiceSystemImplementer.swift
//  Runner
//
//  Created by Rayyan Jafri on 09/05/2024.
//

import Foundation
import MicrosoftCognitiveServicesSpeech
protocol VoiceSystemImplementer : MethodChannelImplementor {
    func handleIntentSpeechRecognized(result: SPXSpeechRecognitionResult)
    func speakText(inputText: String)
    func callLuisAPI(query: String)
    func handleLUISResponse(intentID: String, number: Int?, secondNumber: Int?)
}
