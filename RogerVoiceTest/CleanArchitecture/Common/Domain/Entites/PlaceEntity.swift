//
//  PlaceEntity.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import Foundation

public struct PlaceEntity: Codable, Hashable, Sendable {
    let id: String
    let name: String
    let stopArea: StopAreaEntity?
    var isFavorite: Bool

    public func withFavoriteStatus(_ isFavorite: Bool) -> PlaceEntity {
        PlaceEntity(id: id, name: name, stopArea: stopArea, isFavorite: isFavorite)
    }
}
