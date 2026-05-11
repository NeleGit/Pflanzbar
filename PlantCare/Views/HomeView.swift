//
//  HomeView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 11.05.26.
//

import SwiftUI

// Home screen: Overview and quick actions
struct HomeView: View {
    var body: some View {
        ZStack {
            // Full screen background color
            Color("Sand")
                .ignoresSafeArea()

            Text("Home View")
        }
    }
}

#Preview {
    HomeView()
}
