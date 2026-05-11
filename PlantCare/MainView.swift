//
//  MainView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 11.05.26.
//

import SwiftUI

// MainView: Root view with a 5-tab bottom navigation bar
struct MainView: View {
    // Tracks the currently active tab
    @State private var selectedTab: Int = 0

    var body: some View {
        ZStack {
            // Global background for all screens
            BackgroundView()

            VStack {
                // Content area: shows the view for the selected tab
                switch selectedTab {
                case 0: HomeView()
                case 1: JungleView()
                case 2: ScanView()
                case 3: PlanView()
                case 4: SettingsView()
                default: HomeView()
                }

                Spacer()

                // Custom Tab Bar with DarkGreen background
                HStack {
                    TabBarButton(icon: "house.fill", title: "Home", tag: 0, selectedTab: $selectedTab)
                    TabBarButton(icon: "leaf.fill", title: "Jungle", tag: 1, selectedTab: $selectedTab)
                    TabBarButton(icon: "camera.fill", title: "Scan", tag: 2, selectedTab: $selectedTab)
                    TabBarButton(icon: "calendar", title: "Plan", tag: 3, selectedTab: $selectedTab)
                    TabBarButton(icon: "gearshape.fill", title: "Settings", tag: 4, selectedTab: $selectedTab)
                }
                .padding(.top, 12)
                .padding(.bottom, 28)
                .frame(maxWidth: .infinity)
                .background(Color("DarkGreen"))
            }
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

// Reusable button for each tab
struct TabBarButton: View {
    let icon: String
    let title: String
    let tag: Int
    @Binding var selectedTab: Int

    var body: some View {
        Button {
            selectedTab = tag
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                Text(title)
                    .font(.caption2)
            }
            .frame(maxWidth: .infinity)
            // Active tab: HTWGreen, inactive: semi-transparent white
            .foregroundColor(selectedTab == tag ? Color("HTWGreen") : .white.opacity(0.6))
        }
    }
}

// Xcode Canvas Preview
#Preview {
    MainView()
}
