//
//  DateFormatter.swift
//  RogerVoiceFoundation
//
//  Created by Guillaume Mirambeau on 02/10/2024.
//

import Foundation

extension DateFormatter {
    public static var navitiaApiFormatter: DateFormatter {
//        let formatter = DateFormatter()
//        formatter.dateFormat = Date.Format.ISO8601_SSSZZZZZ.rawValue
//        formatter.calendar = Calendar(identifier: .iso8601)
//        formatter.locale = Locale(identifier: "en_US_POSIX")
//
//        return formatter

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyyMMdd'T'HHmmss"
        return dateFormatter
    }
}
