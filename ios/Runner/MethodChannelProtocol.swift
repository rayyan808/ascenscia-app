//
//  MethodChannelProtocol.swift
//  Runner
//
//  Created by Rayyan Jafri on 15/05/2024.
//

import Foundation
protocol MethodChannelImplementor {
    func methodChannelHandler(call: FlutterMethodCall, result: @escaping FlutterResult)
}
