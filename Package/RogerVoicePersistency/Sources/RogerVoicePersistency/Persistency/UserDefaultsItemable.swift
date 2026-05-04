//
//  UserDefaultsItemable.swift
//  RogerVoiceFoundation
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import Foundation

public protocol UserDefaultsItemable {
    var store: UserDefaults { get }
    var key: String { get }
}

public extension UserDefaultsItemable {

    func value<T>(from overridenSource: UserDefaults? = nil) -> T? {
        return (overridenSource ?? store).value(for: key)
    }

    @discardableResult
    func update<T: Equatable>(with newValue: T?) -> Bool {
        let success: Bool
        if let newValue {
            success = store.update(newValue, for: key)
        } else {
            success = store.flush(for: key)
        }

        if success {
            NotificationCenter.default.post(name: .userDefaultsDidChange, object: [(key: key, value: value() as Any?)])
        }

        return success
    }

    @discardableResult
    func flush(from overridenSource: UserDefaults? = nil) -> Bool {
        guard store.dictionaryRepresentation().keys.contains(key) else { return true }
        let success = (overridenSource ?? store).flush(for: key)

        if success {
            NotificationCenter.default.post(name: .userDefaultsDidChange, object: [(key: key, value: nil as Any?)])
        }

        return success
    }

}

public extension Array where Element == UserDefaultsItemable {

    @discardableResult
    func flush(from overridenSource: UserDefaults? = nil) -> Bool {
        let sources = Set<UserDefaults>(map { $0.store })

        return sources.filter { source in
            let keys = filter { $0.store == source && $0.store.dictionaryRepresentation().keys.contains($0.key) }.map { $0.key }
            let success = (overridenSource ?? source).flush(for: keys)

            if success {
                let changes = keys.compactMap { (key: $0, value: nil as Any?) }
                NotificationCenter.default.post(name: .userDefaultsDidChange, object: changes)
            }

            return success == false
        }.count == .zero
    }

    @discardableResult
    func migrate(from sourceStore: UserDefaults) -> Bool {
        filter { item in
            var success = true
            if sourceStore.hasValue(for: item.key), !item.store.hasValue(for: item.key) {
                item.store.set(sourceStore.value(for: item.key), forKey: item.key)
                let successCreate = item.store.hasValue(for: item.key)
                let successDelete = sourceStore.flush(for: item.key)
                success = successCreate && successDelete

                if success {
                    NotificationCenter.default.post(name: .userDefaultsDidChange, object: [item.key: item.value() as Any?])
                }
            }
            return success == false
        }.count == .zero
    }

}
