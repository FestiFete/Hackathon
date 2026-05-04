//
//  NavitiaPathComponent.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import Foundation
import RogerVoiceNetwork

public enum NavitiaPathComponent: APIPathComponentable {
    case v1, coverage, places, lines, departures, custom(value: String)

    public var route: String {
        switch self {
            case .custom(let value):
                return value
            default:
                return "\(self)"
        }
    }
}
