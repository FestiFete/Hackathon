//
//  PersistencyError.swift
//  RogerVoicePersistency
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

import Foundation

public enum PersistencyError: Error {
    case alreadyPersisted
    case notManaged
    case decode
    case encode
    case notPersisted
    case readData
}
