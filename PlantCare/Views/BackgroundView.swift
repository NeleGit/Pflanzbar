//
//  BackgroundView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 11.05.26.
//

import SwiftUI

// Reusable background with Sand color and decorative oval (adapts to dark mode)
struct BackgroundView: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            Color("Sand")
                .ignoresSafeArea()

            // Soft glow behind the oval
            Ellipse()
                .fill(colorScheme == .dark
                      ? Color("HTWGreen").opacity(0.15)
                      : Color("DarkGreen").opacity(0.25))
                .frame(width: 700, height: 400)
                .position(x: 150, y: -60)
                .blur(radius: 40)

            // Decorative oval in the top-left corner (only 1/4 visible)
            Ellipse()
                .fill(colorScheme == .dark
                      ? LinearGradient(colors: [Color("HTWGreen").opacity(0.4), Color("DarkGreen").opacity(0.2)], startPoint: .topLeading, endPoint: .bottomTrailing)
                      : LinearGradient(colors: [Color("DarkGreen"), Color("DarkGreen")], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 550, height: 300)
                .position(x: 150, y: -50)

            // Subtle tint at the bottom for Liquid Glass tab bar
            VStack {
                Spacer()
                Color(colorScheme == .dark ? "HTWGreen" : "DarkGreen")
                    .opacity(colorScheme == .dark ? 0.15 : 0.3)
                    .frame(height: 100)
                    .blur(radius: 40)
            }
            .ignoresSafeArea()
        }
    }
}

#Preview {
    BackgroundView()
        .preferredColorScheme(.dark)
}
