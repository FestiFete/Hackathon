//
//  PlaceDetailView.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

import SwiftUI
import RogerVoiceFoundation

struct LinesView: View {

    @State var viewModel: LinesViewModelProtocol

    var onTimetableCellTap: (LineEntity) -> Void

    var body: some View {
        ZStack {
            VStack(alignment: .leading) {
                if let lines = viewModel.placeLines {
                    ScrollView {
                        LazyVStack(alignment: .leading) {
                            ForEach(lines, id: \.id) { line in
                                LineCell(line: line)
                                    .frame(maxWidth: .infinity, maxHeight: 85)
                                    .padding()
                                    .background(.appWhite)
                                    .cornerRadius(16)
                                    .onTapGesture {
                                        onTimetableCellTap(line)
                                    }
                            }
                        }
                        .padding()
                    }
                    .background(.appBackground)
                } else {
                    Text(String(localized: "EmptyLines"))
                        .textStyle(SwiftUITypography.primaryDescription)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(.appBackground)
                }
            }
            .background(.appGreen)
        }
    }
}

#Preview {
    let commercialMode = LineCommercialModeEntity(id: "commercial_mode:Bus", name: "Bus")
    let line = LineEntity(id: "line:IDFM:C00163", name: "Rambouillet - Gros Billot", commercialMode: commercialMode, color: "E180AD", textColor: "FFFFFF", code: "1")
    let stopArea = StopAreaEntity(lines: [line])
    let place = PlaceEntity(id: "id", name: "Rambouillet (Rambouillet)", stopArea: stopArea, isFavorite: false)

    let viewModel = LinesViewModel(place: place)
    LinesView(viewModel: viewModel) { line in
        #if DEBUG
            LogManager.log("Preview LineCell did tap :\(line)", type: .debug, category: .ui)
        #endif
    }
}
