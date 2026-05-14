//
//  SplashView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 13.05.26.
//

import SwiftUI

// Splash screen: Shown on app launch before navigating to main content
struct SplashView: View {
    var body: some View {
        ZStack {
            Color("Sand")
                .ignoresSafeArea()

            // Placeholder for plant animation (replace with Lottie later)
            VStack(spacing: 20) {
                Image(systemName: "leaf.fill")
                    .font(.system(size: 80))
                    .foregroundColor(Color("HTWGreen"))
                    .symbolEffect(.rotate.clockwise.wholeSymbol, options: .repeat(.periodic(delay: 0.0)))

                Text("Pflanzbar")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
            }

            // Footer: HTW and IMI logos
            VStack {
                Spacer()
                HStack(spacing: 16) {
                    Text("HTW Berlin")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(Color("DarkGreen").opacity(0.6))
                    Text("•")
                        .foregroundColor(Color("DarkGreen").opacity(0.4))
                    Text("IMI")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(Color("DarkGreen").opacity(0.6))
                }
                .padding(.bottom, 100)
            }
        }
    }
}

#Preview {
    SplashView()
}
