//
//  BackgroundView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 11.05.26.
//

import SwiftUI

// Reusable background with organic blob shapes (modern abstract plant aesthetic)
struct BackgroundView: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            Color("Sand")
                .ignoresSafeArea()

            // Organic blob shapes - layered for depth
            GeometryReader { geo in
                // Large background blob (top-right)
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color("HTWGreen").opacity(colorScheme == .dark ? 0.12 : 0.08),
                                Color("HTWGreen").opacity(0)
                            ],
                            center: .center,
                            startRadius: 20,
                            endRadius: 200
                        )
                    )
                    .frame(width: 400, height: 400)
                    .position(x: geo.size.width * 0.85, y: geo.size.height * 0.15)

                // Medium accent blob (top-left)
                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color("DarkGreen").opacity(colorScheme == .dark ? 0.2 : 0.15),
                                Color("DarkGreen").opacity(0)
                            ],
                            center: .center,
                            startRadius: 10,
                            endRadius: 150
                        )
                    )
                    .frame(width: 300, height: 350)
                    .position(x: geo.size.width * 0.1, y: geo.size.height * 0.08)

                // Small vibrant blob (center-left)
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color("HTWGreen").opacity(colorScheme == .dark ? 0.15 : 0.1),
                                Color("HTWGreen").opacity(0)
                            ],
                            center: .center,
                            startRadius: 5,
                            endRadius: 80
                        )
                    )
                    .frame(width: 160, height: 160)
                    .position(x: geo.size.width * 0.2, y: geo.size.height * 0.45)

                // Bottom-right warm glow
                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color("HTWGreen").opacity(colorScheme == .dark ? 0.08 : 0.05),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 30,
                            endRadius: 180
                        )
                    )
                    .frame(width: 350, height: 250)
                    .position(x: geo.size.width * 0.75, y: geo.size.height * 0.7)
            }
            .ignoresSafeArea()

            // Subtle tint at the bottom for Liquid Glass tab bar
            VStack {
                Spacer()
                Color(colorScheme == .dark ? "HTWGreen" : "DarkGreen")
                    .opacity(colorScheme == .dark ? 0.15 : 0.25)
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
