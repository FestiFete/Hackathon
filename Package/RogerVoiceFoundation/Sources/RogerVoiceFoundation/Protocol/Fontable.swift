//
//  Fontable.swift
//  RogerVoiceFoundation
//
//  Created by Guillaume Mirambeau on 03/10/2024.
//


public protocol Fontable {
    var fontName: String { get }
}

extension Fontable {
    var fontName: String { "" }
}
