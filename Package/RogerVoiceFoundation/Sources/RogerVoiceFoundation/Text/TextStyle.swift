//
//  TextStyle.swift
//  RogerVoiceFoundation
//
//  Created by Guillaume Mirambeau on 03/10/2024.
//

import SwiftUI

public struct UIKitTextStyle: Sendable {
    public let font: UIFont?
    let color: UIColor?

    public init(font: UIFont?, color: UIColor?) {
        self.font = font
        self.color = color
    }
}

public struct SwiftUITextStyle: Sendable {
    let font: Font
    let color: Color

    public init(font: Font, color: Color) {
        self.font = font
        self.color = color
    }
}
