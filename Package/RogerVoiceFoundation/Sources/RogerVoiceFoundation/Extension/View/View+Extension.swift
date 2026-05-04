//
//  View+Extension.swift
//  RogerVoiceFoundation
//
//  Created by Guillaume Mirambeau on 08/10/2024.
//

import SwiftUI

public extension View {
    @ViewBuilder
    func alignement(_ alignement: FrameAlignement) -> some View {
        switch alignement {
            case .top:
                self.frame(maxHeight: .infinity, alignment: .top)
            case .bottom:
                self.frame(maxHeight: .infinity, alignment: .bottom)
            case .leading:
                self.frame(maxWidth: .infinity, alignment: .leading)
            case .trailing:
                self.frame(maxWidth: .infinity, alignment: .trailing)
            case .center:
                self.frame(maxWidth: .infinity, alignment: .center)
        }
    }
}
