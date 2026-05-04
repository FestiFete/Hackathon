//
//  AppConfiguration.swift
//  RogerVoiceTest
//
//  Created by Claude Code on 25/10/2024.
//

import Foundation

// MARK: - AppConfiguration Protocol

/// Protocol defining application-wide configuration
/// Allows for easy testing and configuration changes without modifying code
public protocol AppConfigurationProtocol {
    /// Default region for API calls
    var defaultRegion: String { get }
}

// MARK: - AppConfiguration Implementation

/// Default implementation of AppConfiguration
/// Loads configuration from Info.plist or uses sensible defaults
public class AppConfiguration: AppConfigurationProtocol {

    public var defaultRegion: String {
        // Try to load from Info.plist, fallback to "fr-idf"
        if let region = Bundle.main.object(forInfoDictionaryKey: "DefaultRegion") as? String {
            return region
        }
        return "fr-idf"
    }

    public init() {}
}
