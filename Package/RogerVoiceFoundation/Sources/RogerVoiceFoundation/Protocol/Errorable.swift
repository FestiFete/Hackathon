//
//  Errorable.swift
//  RogerVoiceFoundation
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import Foundation

public protocol Errorable: Error {
    var domain: String { get }
    var code: Int { get }
    var message: String? { get }
}
