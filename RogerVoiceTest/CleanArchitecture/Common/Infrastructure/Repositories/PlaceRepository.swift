//
//  PlaceRepository.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import Foundation

/// Implementation of PlaceRepositoryProtocol
/// This class belongs to the Infrastructure layer and handles:
/// - Fetching data from remote data source
/// - Converting DTOs to Domain Entities (using Mappers)
/// - Hiding infrastructure details from the Domain layer
public struct PlaceRepository {
    let remoteDatasource: RemoteDatasourceProtocol

    public init(remoteDatasource: RemoteDatasourceProtocol) {
        self.remoteDatasource = remoteDatasource
    }
}

extension PlaceRepository: PlaceRepositoryProtocol {
    /// Fetches places and converts DTOs to Entities
    /// ✅ CLEAN ARCHITECTURE: Receives DTOs from DataSource, maps to Entities for Domain
    /// ✅ TYPE-SAFE: Direct array mapping, no wrapper unwrapping needed
    public func fetchPlaces(region: String, query: String) async throws -> [PlaceEntity] {
        let placeDtos = try await remoteDatasource.fetchPlaces(region: region, query: query)
        return placeDtos.map { PlaceMapper.toEntity(from: $0) }
    }

    /// Fetches departures and converts DTOs to Entities
    /// ✅ CLEAN ARCHITECTURE: Receives DTOs from DataSource, maps to Entities for Domain
    /// ✅ TYPE-SAFE: Direct array mapping, no wrapper unwrapping needed
    public func fetchPlaceDepartures(region: String, lineId: String, date: String) async throws -> [DepartureEntity] {
        let departureDtos = try await remoteDatasource.fetchPlaceDepartures(region: region, lineId: lineId, date: date)
        return departureDtos.map { DepartureMapper.toEntity(from: $0) }
    }
}
