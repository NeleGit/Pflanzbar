//
//  BackgroundView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 11.05.26.
//

import SwiftUI

// Reusable background with Sand color and decorative DarkGreen oval
struct BackgroundView: View {
    var body: some View {
        ZStack {
            Color("Sand")
                .ignoresSafeArea()

            // Soft glow behind the oval
            Ellipse()
                .fill(Color("DarkGreen").opacity(0.25))
                .frame(width: 700, height: 400)
                .position(x: 150, y: -60)
                .blur(radius: 40)

            // Decorative oval in the top-left corner (only 1/4 visible)
            Ellipse()
                .fill(Color("DarkGreen"))
                .frame(width: 550, height: 300)
                .position(x: 150, y: -50)

            // Subtle tint at the bottom for Liquid Glass tab bar
            VStack {
                Spacer()
                Color("DarkGreen")
                    .opacity(0.3)
                    .frame(height: 100)
                    .blur(radius: 40)
            }
            .ignoresSafeArea()
        }
    }
}

#Preview {
    BackgroundView()
}
