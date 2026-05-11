import SwiftUI

// Jungle screen: Digital plant collection
struct JungleView: View {
    var body: some View {
        ZStack {
            // Full screen background color
            Color("Sand")
                .ignoresSafeArea()

            Text("Jungle View")
        }
    }
}

#Preview {
    JungleView()
}
