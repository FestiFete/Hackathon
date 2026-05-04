//
//  TimetableViewModel.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 02/10/2024.
//

import Foundation
import Observation
import RogerVoiceFoundation

protocol TimetableViewModelProtocol: Sendable {
    var line: LineEntity { get }
    var departures: [DepartureEntity] { get }
    var isLoading: Bool { get }
    var isPullingDown: Bool { get set }
    func fetchDepartures() async throws
    func fetchDeparturesFromPullDown() async throws
}

@Observable
public class TimetableViewModel: TimetableViewModelProtocol, @unchecked Sendable {
    private var fetchDepartureUseCase: FetchDeparturesUseCaseProtocol
    let line: LineEntity
    var departures: [DepartureEntity] = []
    private(set) var isLoading: Bool = false
    var isPullingDown: Bool = false

    public init(line: LineEntity,
                fetchDeparturesUseCase: FetchDeparturesUseCaseProtocol) {
        self.fetchDepartureUseCase = fetchDeparturesUseCase
        self.line = line
    }

    public func fetchDepartures() async throws {
        #if DEBUG
            if ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1" {
                isLoading = isPullingDown ? false : true

                let route = RouteEntity(name: "Collège Racinay")
                let stopDateTime = TimeEntity(departureDateTime: Date())
                let displayInformations = InfoEntity(direction: "Gare de Rambouillet - Prairie (Rambouillet)", commercialMode: .bus, label: "1", color: "E180AD", textColor: "FFFFFF", code: "1")
                let departure = DepartureEntity(id: UUID(), route: route, stopDateTime: stopDateTime, displayInformations: displayInformations)

                self.departures = [departure]

                isLoading = false

                return
            }
        #endif

        isLoading = isPullingDown ? false : true
        self.departures = try await fetchDepartureUseCase.fetchPlaceDepartures(lineId: line.id,
                                                                               date: Date().toISO8601)
        isLoading = false
    }

    public func fetchDeparturesFromPullDown() async throws {
        isPullingDown = true
        try await fetchDepartures()
        isPullingDown = false
    }
}
