//
//  String+Extension.swift
//  RogerVoiceFoundation
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//


import Foundation

public extension String {
    static let slash = "/"
    static let empty = ""

    static func localized(fromKey key: String, argument: String) -> String {
        String(format: NSLocalizedString(key, comment: String.empty), argument)
    }
}
