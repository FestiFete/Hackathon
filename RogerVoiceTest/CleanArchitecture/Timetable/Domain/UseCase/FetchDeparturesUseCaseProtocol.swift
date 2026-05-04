//
//  FetchDeparturesUseCaseProtocol.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

public protocol FetchDeparturesUseCaseProtocol {
    func fetchPlaceDepartures(lineId: String, date: String) async throws -> [DepartureEntity]
}
