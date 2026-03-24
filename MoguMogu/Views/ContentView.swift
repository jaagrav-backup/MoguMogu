//
//  ContentView.swift
//  MoguMogu
//
//  Created by Jaagrav Seal on 24/03/26.
//

import SwiftUI

#if canImport(FoundationModels)
import FoundationModels
#endif

struct ContentView: View {
    @State private var isIntelligenceAvailable: Bool = false

    var body: some View {
        TabView {
            Tab {
                AboutMeScreen()
            } label: {
                Image(systemName: "lock.heart.fill")
                Text("About Me")
            }

            Tab {
                DrawingBoardScreen()
            } label: {
                Image(systemName: "hand.draw.fill")
                Text("Drawing Board")
            }
            
            if isIntelligenceAvailable {
                Tab(role: .search) {
                    ComplimentGeneratorScreen()
                } label: {
                    Image(systemName: "sparkles")
                    Text("AI")
                }
            }
        }
        .onAppear(perform: checkIntelligenceAvailability)
    }

    // MARK: - Apple Intelligence check

    private func checkIntelligenceAvailability() {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            if case .available = SystemLanguageModel.default.availability {
                isIntelligenceAvailable = true
            }
        }
        #endif
    }
}

#Preview {
    ContentView()
}
