//
//  plop.swift
//  RogerVoiceFoundation
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

import Foundation

public typealias UserDefaultDidChangeObject = (key: String, value: Any?)

public extension Notification.Name {
    static let userDefaultsDidChange = Notification.Name("userDefaultsDidChange")
}

public extension Array where Element == Notification.Name {

    func addObserver(_ observer: Any, selector: Selector, object: Any? = nil, center: NotificationCenter) {
        center.addObserver(observer, selector: selector, names: self, object: object)
    }

    func removeObserver(_ observer: Any, object: Any? = nil, center: NotificationCenter) {
        center.removeObserver(observer, names: self, object: object)
    }

}
