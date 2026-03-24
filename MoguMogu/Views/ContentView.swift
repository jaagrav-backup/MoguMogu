//
//  ContentView.swift
//  MoguMogu
//
//  Created by Jaagrav Seal on 24/03/26.
//

import SwiftUI

struct ContentView: View {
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
        }
    }
}

#Preview {
    ContentView()
}
