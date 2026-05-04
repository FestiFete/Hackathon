//
//  Text+Extension.swift
//  RogerVoiceFoundation
//
//  Created by Guillaume Mirambeau on 03/10/2024.
//

import SwiftUI

public extension Text {
    func textStyle(_ style: SwiftUITextStyle) -> some View {
        self.modifier(DesignSystemFontModifier(font: style.font, color: style.color))
    }
}
