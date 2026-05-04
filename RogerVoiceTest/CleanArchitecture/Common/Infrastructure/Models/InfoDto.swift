//
//  InfoDto.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

import Foundation

public struct InfoDto: Codable {
    let direction: String
    let commercialMode: CommercialModeDto
    let label: String
    let color: String
    let textColor: String
    let code: String
}
