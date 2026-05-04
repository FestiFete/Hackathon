//
//  PlaceMapper.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

import Foundation

struct DepartureMapper {

    static func toEntity(from departure: DepartureDto) -> DepartureEntity {
        let route = RouteEntity(name: departure.route.name)
        let stopDatetime = TimeEntity(departureDateTime: departure.stopDateTime.departureDateTime)
        let commercialMode = CommercialModeEntity(rawValue: departure.displayInformations.commercialMode.rawValue)
        let displayInformations = InfoEntity(direction: departure.displayInformations.direction,
                                             commercialMode: commercialMode ?? .undefined,
                                             label: departure.displayInformations.label,
                                             color: departure.displayInformations.color,
                                             textColor: departure.displayInformations.textColor,
                                             code: departure.displayInformations.code)

        return DepartureEntity(id: UUID(), route: route, stopDateTime: stopDatetime, displayInformations: displayInformations)
    }

    static func toDto(from departure: DepartureEntity) -> DepartureDto {
        let route = RouteDto(name: departure.route.name)
        let stopDatetime = TimeDto(departureDateTime: departure.stopDateTime.departureDateTime)
        let commercialMode = CommercialModeDto(rawValue: departure.displayInformations.commercialMode.rawValue)
        let displayInformations = InfoDto(direction: departure.displayInformations.direction,
                                          commercialMode: commercialMode,
                                          label: (departure.displayInformations.label),
                                          color: departure.displayInformations.color,
                                          textColor: (departure.displayInformations.textColor),
                                          code: departure.displayInformations.code)

        return DepartureDto(route: route, stopDateTime: stopDatetime, displayInformations: displayInformations)
    }

}
