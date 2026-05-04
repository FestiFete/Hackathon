//
//  PersistencyType.swift
//  RogerVoicePersistency
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import Foundation

public enum PersistencyType: Int, Codable {
    case places

    private enum PersistencyUserDefaultsItem: UserDefaultsItemable {
        case places

        public var store: UserDefaults { .standard }

        public var key: String {
            switch self {
                case .places:
                    return "persistedPlaces"

            }
        }
    }

    public var userDefaultsItem: UserDefaultsItemable {
        switch self {
            case .places:
                return PersistencyUserDefaultsItem.places
        }
    }

}
