//
//  DepartureDto.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

import Foundation

public struct DepartureDto: Codable {
    let route: RouteDto
    let stopDateTime: TimeDto
    let displayInformations: InfoDto
}
