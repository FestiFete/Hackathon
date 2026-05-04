//
//  Logger.swift
//
//
//  Created by Guillaume Mirambeau on 24/07/2024.
//

import Foundation
import OSLog

public enum LogCategory: String {
    case ui, network, analytics, persistency

    var prefix: String {
        switch self {
            case .ui: return "🎨"
            case .network: return "☁️"
            case .analytics: return "📊"
            case .persistency: return "💾"
        }
    }

    var isKeyEnable: Bool {
        switch self {
            case .ui: return ProcessInfo.isKeyEnable(.uiLogMode)
            case .network: return ProcessInfo.isKeyEnable(.networkLogMode)
            case .analytics: return ProcessInfo.isKeyEnable(.analyticsLogMode)
            case .persistency: return ProcessInfo.isKeyEnable(.persistencyLogMode)
        }
    }
}

public struct LogManager {
    static let uiLogger = Logger(subsystem: Bundle.main.bundleIdentifier!, category: LogCategory.ui.rawValue)
    static let networkLogger = Logger(subsystem: Bundle.main.bundleIdentifier!, category: LogCategory.network.rawValue)
    static let analyticsLogger = Logger(subsystem: Bundle.main.bundleIdentifier!, category: LogCategory.analytics.rawValue)
    static let persistencyLogger = Logger(subsystem: Bundle.main.bundleIdentifier!, category: LogCategory.persistency.rawValue)

    public static func log(_ message: String?, type: OSLogType = .default, category: LogCategory = .ui) {
        guard category.isKeyEnable == true,
              let message else { return }

        let logger = logger(from: category)

        switch type {
            case .debug:
                logger.debug("\(category.prefix) \(message, privacy: .public)")
            case .info:
                logger.info("\(category.prefix) \(message, privacy: .public)")
            case .error:
                logger.error("\(category.prefix) \(message, privacy: .public)")
            case .fault:
                logger.fault("\(category.prefix) \(message, privacy: .public)")
            default:
                logger.log("\(category.prefix) \(message, privacy: .public)")
        }
    }

    private static func logger(from category: LogCategory) -> Logger {
        switch category {
            case .ui:
                uiLogger
            case .network:
                networkLogger
            case .analytics:
                analyticsLogger
            case .persistency:
                persistencyLogger
        }
    }
}
