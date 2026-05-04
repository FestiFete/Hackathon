//
//  PlaceMapper.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import Foundation

struct PlaceMapper {

    static func toEntity(from place: PlaceDto) -> PlaceEntity {
        guard let stopAreaDto = place.stopArea else {
            return PlaceEntity(id: place.id, name: place.name, stopArea: nil, isFavorite: false)
        }

        let lines = stopAreaDto.lines.map({
            let lineCommercialMode = LineCommercialModeEntity(id: $0.commercialMode.id, name: $0.commercialMode.name)
            return LineEntity(id: $0.id, name: $0.name, commercialMode: lineCommercialMode, color: $0.color, textColor: $0.textColor, code: $0.code)
        })
        let stopArea = StopAreaEntity(lines: lines)
        return PlaceEntity(id: place.id, name: place.name, stopArea: stopArea, isFavorite: false)
    }

    static func toDto(from place: PlaceEntity) -> PlaceDto {
        guard let stopAreaEntity = place.stopArea else {
            return PlaceDto(id: place.id, name: place.name, stopArea: nil)
        }

        let lines = stopAreaEntity.lines.map({
            let lineCommercialMode = LineCommercialModeDto(id: $0.commercialMode.id, name: $0.commercialMode.name)
            return LineDto(id: $0.id, name: $0.name, commercialMode: lineCommercialMode, color: $0.color, textColor: $0.textColor, code: $0.code)
        })
        let stopArea = StopAreaDto(lines: lines)
        return PlaceDto(id: place.id, name: place.name, stopArea: stopArea)
    }

}
