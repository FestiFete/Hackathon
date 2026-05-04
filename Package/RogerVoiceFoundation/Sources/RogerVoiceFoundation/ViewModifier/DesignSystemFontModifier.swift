//
//  DesignSystemFontModifier.swift
//  RogerVoiceFoundation
//
//  Created by Guillaume Mirambeau on 03/10/2024.
//

import SwiftUI

public struct DesignSystemFontModifier: ViewModifier {
    var font: Font
    var color: Color

    public func body(content: Content) -> some View {
        content
            .font(font)
            .foregroundStyle(color)
    }
}
