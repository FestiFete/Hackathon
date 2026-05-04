//
//  LineDto.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

import Foundation

public struct LineDto: Codable {
    let id: String
    let name: String
    let commercialMode: LineCommercialModeDto
    let color: String
    let textColor: String
    let code: String
}
