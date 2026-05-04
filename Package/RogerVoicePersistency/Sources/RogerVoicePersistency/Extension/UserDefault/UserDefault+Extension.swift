//
//  UserDefault+Extension.swift
//  RogerVoiceFoundation
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import Foundation
import RogerVoiceFoundation

public extension UserDefaults {

    static let suited = UserDefaults(suiteName: BundleHelper.appGroupIdentifier) ?? .standard

    func hasValue(for key: String) -> Bool {
        let hasValue = dictionaryRepresentation().keys.contains { $0 == key }
        #if DEBUG
            LogManager.log("📓 Has key(\(key)) success(\(hasValue ? "✅" : "❌"))", type: .debug, category: .persistency)
        #endif
        return hasValue
    }

    func value<T>(for key: String) -> T? {
        let value = object(forKey: key) as? T
        #if DEBUG
            LogManager.log("📓 Get key(\(key)) value(\(String(describing: value)))", type: .debug, category: .persistency)
        #endif
        return value
    }

    func update<T: Equatable>(_ value: T, for key: String) -> Bool {
        set(value, forKey: key)
        let updatedValue: T? = self.value(for: key)
        let success = (updatedValue == value)
        #if DEBUG
            LogManager.log("📓 Update key(\(key)) value(\(String(describing: updatedValue))) success(\(success ? "✅" : "❌"))", type: .debug, category: .persistency)
        #endif
        return success
    }

    func flush(for key: String) -> Bool {
        removeObject(forKey: key)
        let success = !hasValue(for: key)
        #if DEBUG
            LogManager.log("📓 Clear key(\(key)) success(\(success ? "✅" : "❌"))", type: .debug, category: .persistency)
        #endif
        return success
    }

    func flush(for keys: [String]) -> Bool {
        keys.filter {
            return flush(for: $0)
        }.count == keys.count
    }

    func flushAll() -> Bool {
        let referenceUserDefaults = UserDefaults()
        dictionaryRepresentation().forEach { removeObject(forKey: $0.key) }
        return referenceUserDefaults.dictionaryRepresentation().keys.sorted() == dictionaryRepresentation().keys.sorted()
    }

    @discardableResult
    static func flushAll() -> Bool {
        return [UserDefaults.standard, UserDefaults.suited].filter { store in
            let keys = store.dictionaryRepresentation().keys
            let success = store.flushAll()

            if success {
                let changes: [UserDefaultDidChangeObject] = keys.compactMap { (key: $0, value: store.object(forKey: $0)) }
                NotificationCenter.default.post(name: .userDefaultsDidChange, object: changes)
            }

            return success == false
        }.count == .zero
    }

}
