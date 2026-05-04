//
//  PlaceDto.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import Foundation

public struct PlaceDto: Codable {
    let id: String
    let name: String
    let stopArea: StopAreaDto?
}
