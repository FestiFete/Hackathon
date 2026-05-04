//
//  TimetableView.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 02/10/2024.
//

import SwiftUI
import RogerVoiceFoundation

struct TimetableView: View {

    @State var viewModel: TimetableViewModelProtocol

    var body: some View {
        ZStack {
            VStack(alignment: .leading) {
                if !viewModel.departures.isEmpty {
                    ScrollView {
                        LazyVStack(alignment: .leading) {
                            ForEach(viewModel.departures, id: \.id) { departure in
                                TimetableCell(departure: departure)
                                    .frame(maxWidth: .infinity, maxHeight: 85)
                                    .padding()
                                    .background(.appWhite)
                                    .cornerRadius(16)
                            }
                        }
                        .padding()
                    }
                    .background(.appBackground)
                } else {
                    Text(String(localized: "EmptyDepartures"))
                        .textStyle(SwiftUITypography.primaryDescription)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(.appBackground)
                }
            }
            .background(.appGreen)

            if viewModel.isLoading {
                ProgressView()
            }
        }
        .task {

            do {
                try await viewModel.fetchDepartures()
            } catch {
                #if DEBUG
                    LogManager.log("Task error: \(String(describing: error))", type: .error, category: .ui)
                #endif
            }

        }
        .refreshable {
            do {
                try await viewModel.fetchDeparturesFromPullDown()
            } catch {
                #if DEBUG
                    LogManager.log("Refreshable error: \(String(describing: error))", type: .error, category: .ui)
                #endif
            }

        }
    }
}

#Preview {
    let containter = DefaultDIContainer()
    let commercialMode = LineCommercialModeEntity(id: "commercial_mode:Bus", name: "Bus")
    let line = LineEntity(id: "line:IDFM:C00163", name: "Rambouillet - Gros Billot", commercialMode: commercialMode, color: "E180AD", textColor: "FFFFFF", code: "1")
    let viewModel = TimetableViewModel(line: line,
                                       fetchDeparturesUseCase: containter.makeFetchDeparturesUseCase())
    TimetableView(viewModel: viewModel)
}
