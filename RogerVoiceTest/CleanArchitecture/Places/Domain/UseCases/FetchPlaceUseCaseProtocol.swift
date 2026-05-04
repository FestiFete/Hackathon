//
//  FetchPlaceUseCaseProtocol.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

public protocol FetchPlaceUseCaseProtocol: Sendable {
    func fetchPlaces(query: String) async throws -> [PlaceEntity]
}
