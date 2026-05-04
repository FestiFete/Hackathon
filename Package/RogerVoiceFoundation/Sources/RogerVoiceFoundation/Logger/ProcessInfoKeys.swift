//
//  ProcessInfoKeys.swift
//  RogerVoiceFoundation
//
//  Created by Guillaume Mirambeau on 04/10/2024.
//

import Foundation

public enum ProcessInfoKeys: String, CaseIterable {
    case analyticsLogMode = "ANALYTICS_LOG_MODE"
    case uiLogMode = "UI_LOG_MODE"
    case persistencyLogMode = "PERSISTENCY_LOG_MODE"
    case networkLogMode = "NETWORK_LOG_MODE"
}

extension ProcessInfoKeys {
    var icon: String? {
        switch self {
            case .networkLogMode: return "☁️"
            case .analyticsLogMode: return "📊"
            case .uiLogMode: return "🎨"
            case .persistencyLogMode: return "💾"
        }
    }
}

enum ProcessInfoValues: String {
    case enable
}

extension ProcessInfo {

    public static func isKeyEnable(_ processInfoKey: ProcessInfoKeys) -> Bool {
        return (ProcessInfo.processInfo.environment[processInfoKey.rawValue] == ProcessInfoValues.enable.rawValue) ? true : false
    }

    public static func value(forKey processInfoKey: ProcessInfoKeys) -> String? {
        return ProcessInfo.processInfo.environment[processInfoKey.rawValue]
    }

}
