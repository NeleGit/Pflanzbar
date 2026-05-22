//
//  ScanView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 12.05.26.
//

import PhotosUI
import SwiftUI

// Scan screen: AI-powered plant recognition
struct ScanView: View {
    let permissionCoordinator: PermissionCoordinator

    @State private var showPhotoPicker: Bool = false
    @State private var selectedPhotoItem: PhotosPickerItem?

    var body: some View {
        ZStack {
            BackgroundView()

            VStack(spacing: 16) {
                Text("Scan View")

                Button {
                    permissionCoordinator.requestPhotoLibraryPermissionIfNeeded { isAllowed in
                        guard isAllowed else { return }

                        showPhotoPicker = true
                    }
                } label: {
                    Label("Choose from Gallery", systemImage: "photo.on.rectangle")
                        .font(.system(size: 15, weight: .medium))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.white.opacity(0.75))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
                .foregroundColor(Color("HTWGreen"))
            }
        }
        .photosPicker(
            isPresented: $showPhotoPicker,
            selection: $selectedPhotoItem,
            matching: .images
        )
    }
}

#Preview {
    ScanView(permissionCoordinator: PermissionCoordinator())
}
