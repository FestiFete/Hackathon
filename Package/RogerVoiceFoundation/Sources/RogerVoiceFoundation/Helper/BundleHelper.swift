//
//  BundleHelper.swift
//  RogerVoiceFoundation
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import Foundation

public struct BundleHelper {

    struct BundleKeys {
        static let appIdentifierPrefix = "AppIdentifierPrefix"
        static let appGroupIdentifierPrefix = "group."
        static let appBundleIdentifier = "ROGERVOICE_BUNDLE_IDENTIFIER"
    }

    public static let keychainAccessGroup = "\((try? BundleHelper.value(for: BundleKeys.appIdentifierPrefix)) ?? "")\(Bundle.main.object(forInfoDictionaryKey: BundleKeys.appBundleIdentifier) ?? "")"
    public static let appGroupIdentifier = "\(BundleKeys.appGroupIdentifierPrefix)\(Bundle.main.object(forInfoDictionaryKey: BundleKeys.appBundleIdentifier) ?? "")"

    public enum Error: Swift.Error {
        case missingKey, invalidValue
    }

    public static func value<T>(for key: String) throws -> T where T: LosslessStringConvertible {
        guard let object = Bundle.main.object(forInfoDictionaryKey: key) else {
            throw Error.missingKey
        }

        switch object {
            case let value as T:
                return value
            case let string as String:
                guard let value = T(string) else { fallthrough }
                return value
            default:
                throw Error.invalidValue
        }
    }
}
