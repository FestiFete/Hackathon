//
//  CommercialModeEntity.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

import Foundation

public enum CommercialModeEntity: String, Codable {
    case undefined, bus, metro, train

    var transportationImageName: String {
        return self.rawValue
    }
}
