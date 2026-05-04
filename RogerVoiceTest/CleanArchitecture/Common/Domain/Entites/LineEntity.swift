//
//  LineEntity.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

import Foundation

public struct LineEntity: Codable, Hashable, Sendable {
    let id: String
    let name: String
    let commercialMode: LineCommercialModeEntity
    let color: String
    let textColor: String
    let code: String
}
