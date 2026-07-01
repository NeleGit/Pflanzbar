//
//  GlassBox.swift
//  PlantCare
//
//  Created by Omid Mohammad on 23.05.26.
//

import SwiftUI

// Reusable glass box with blur + adaptive tint (liquid glass style)
struct GlassBox: ViewModifier {
    var cornerRadius: CGFloat = 12
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(.ultraThinMaterial)
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(colorScheme == .dark
                              ? Color.white.opacity(0.06)
                              : Color.white.opacity(0.4))
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
}

extension View {
    func glassBox(cornerRadius: CGFloat = 12) -> some View {
        modifier(GlassBox(cornerRadius: cornerRadius))
    }
}
