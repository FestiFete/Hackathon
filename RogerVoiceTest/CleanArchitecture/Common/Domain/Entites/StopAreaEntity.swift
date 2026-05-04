//
//  StopAreaEntity.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

import Foundation

struct StopAreaEntity: Codable, Hashable, Sendable {
    let lines: [LineEntity]
}
