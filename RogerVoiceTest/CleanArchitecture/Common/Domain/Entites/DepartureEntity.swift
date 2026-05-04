//
//  DepartureEntity.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

import Foundation

public struct DepartureEntity: Codable, Hashable {
    let id: UUID
    let route: RouteEntity
    let stopDateTime: TimeEntity
    let displayInformations: InfoEntity
}
