import SwiftUI

// Reusable background with Sand color and decorative DarkGreen oval
struct BackgroundView: View {
    var body: some View {
        ZStack {
            // Full screen background color
            Color("Sand")
                .ignoresSafeArea()

            // Decorative oval in the top-left corner (only 1/4 visible)
            Ellipse()
                .fill(Color("DarkGreen"))
                .frame(width: 550, height: 300)
                .position(x: 150, y: -50)
        }
    }
}

#Preview {
    BackgroundView()
}
