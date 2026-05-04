//
//  CustomFont.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 02/10/2024.
//

import RogerVoiceFoundation

extension CustomFont: @retroactive Fontable {
    public var fontName: String {
        switch self {
            case .regular:
                return "Poppins-Regular"
            case .medium:
                return "Poppins-Medium"
            case .bold:
                return "Poppins-Bold"
        }
    }
}
