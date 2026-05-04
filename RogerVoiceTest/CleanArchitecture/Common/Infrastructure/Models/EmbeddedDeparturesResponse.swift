//
//  EmbeddedDeparturesResponse.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

public struct EmbeddedDeparturesResponse<T: Codable>: Codable {
    public var departures: [T]
}
