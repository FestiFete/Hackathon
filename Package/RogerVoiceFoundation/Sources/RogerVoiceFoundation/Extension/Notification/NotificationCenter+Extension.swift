//
//  NotificationCenter+Extension.swift
//  RogerVoiceFoundation
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

import Foundation

extension NotificationCenter {

    func addObserver(_ observer: Any, selector: Selector, names: [Notification.Name], object: Any? = nil) {
        names.forEach {
            addObserver(observer, selector: selector, name: $0, object: object)
        }
    }

    func removeObserver(_ observer: Any, names: [Notification.Name], object: Any? = nil) {
        names.forEach {
            removeObserver(observer, name: $0, object: object)
        }
    }

}
