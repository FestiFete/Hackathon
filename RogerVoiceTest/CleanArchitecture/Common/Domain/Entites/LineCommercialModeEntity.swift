//
//  LineCommercialModeEntity.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 02/10/2024.
//

import Foundation

public struct LineCommercialModeEntity: Codable, Hashable, Sendable {
    let id: String
    let name: String

    var transportationImageName: String {
        switch name {
            case "Bus":
                return "bus"
            case "Métro":
                return "metro"
            case "Train Transilien", "TER", "RER":
                return "train"
            default:
                return "train"
        }
    }
}
