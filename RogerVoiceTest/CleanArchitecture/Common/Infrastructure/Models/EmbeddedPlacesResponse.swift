//
//  EmbeddedPlacesResponse.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import Foundation

public struct EmbeddedPlacesResponse<T: Codable>: Codable {
    public var places: [T]
}
