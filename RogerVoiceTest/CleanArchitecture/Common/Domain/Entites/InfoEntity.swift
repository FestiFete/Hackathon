//
//  InfoEntity.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

import Foundation

public struct InfoEntity: Codable, Hashable {
    let direction: String
    let commercialMode: CommercialModeEntity
    let label: String
    let color: String
    let textColor: String
    let code: String
}
