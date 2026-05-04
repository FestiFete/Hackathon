//
//  Date+Extension.swift
//  RogerVoiceFoundation
//
//  Created by Guillaume Mirambeau on 02/10/2024.
//

import Foundation

public extension Date {
    var toISO8601: String {
        let isoFormatter = ISO8601DateFormatter()
        return isoFormatter.string(from: self)
    }

    var toHourMin: String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "HH:mm"
        return dateFormatter.string(from: self)
    }
}
