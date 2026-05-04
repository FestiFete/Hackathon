//
//  CommercialModeDto.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

public enum CommercialModeDto: String, Codable {
    case undefined, bus, metro, train

    public init(rawValue: RawValue) {
        switch rawValue {
            case "Bus":
                self = .bus
            case "Métro":
                self = .metro
            case "Train Transilien", "TER", "RER":
                self = .train
            default:
                self = .train
        }
    }
}
