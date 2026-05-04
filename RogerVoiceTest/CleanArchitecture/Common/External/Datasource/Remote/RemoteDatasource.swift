//
//  RemoteDatasource.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import Foundation
import RogerVoiceNetwork
import RogerVoiceFoundation

/// TYPE-SAFE Remote Datasource implementation
/// ✅ CLEAN ARCHITECTURE: Unwraps API responses and returns only DTOs
/// ✅ SINGLE RESPONSIBILITY: Handles network details, exposes clean data
/// ✅ Infrastructure detail hidden from upper layers
public struct RemoteDatasource {
    public init() {}
}

extension RemoteDatasource: RemoteDatasourceProtocol {

    // MARK: Places

    /// Fetches places and unwraps the API response
    /// - Returns: Array of PlaceDto - clean and simple
    public func fetchPlaces(region: String, query: String) async throws -> [PlaceDto] {
        guard let domain = NetworkConfiguration.navitiaDomain else { throw(NetworkError.unavailableDomain) }
        let endpoint = NavitiaEndpoint.places(region: region, query: query)

        // Fetch the wrapped response (infrastructure detail)
        let response: EmbeddedPlacesResponse<PlaceDto> = try await RequestManager.requestObject(endpoint: endpoint, for: domain)

        // Return only the data, hiding the wrapper structure
        return response.places
    }

    /// Fetches departures and unwraps the API response
    /// - Returns: Array of DepartureDto - clean and simple
    public func fetchPlaceDepartures(region: String, lineId: String, date: String) async throws -> [DepartureDto] {
        guard let domain = NetworkConfiguration.navitiaDomain else { throw(NetworkError.unavailableDomain) }
        let endpoint = NavitiaEndpoint.placeDepartures(region: region, lineId: lineId, date: date)

        // Fetch the wrapped response (infrastructure detail)
        let response: EmbeddedDeparturesResponse<DepartureDto> = try await RequestManager.requestObject(endpoint: endpoint, for: domain)

        // Return only the data, hiding the wrapper structure
        return response.departures
    }
}
