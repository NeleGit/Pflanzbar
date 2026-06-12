//
//  GlassBox.swift
//  PlantCare
//
//  Created by Omid Mohammad on 23.05.26.
//

import SwiftUI

// Reusable glass box with blur + white tint (liquid glass style)
struct GlassBox: ViewModifier {
    var cornerRadius: CGFloat = 12

    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(.ultraThinMaterial)
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(Color.white.opacity(0.4))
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
