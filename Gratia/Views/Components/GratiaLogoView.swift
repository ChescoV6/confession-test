import SwiftUI

struct GratiaLogoView: View {
    let maxWidth: CGFloat

    var body: some View {
        Image("GratiaLogo")
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .foregroundStyle(GratiaTheme.ivory)
            .frame(maxWidth: maxWidth)
            .accessibilityLabel("Gratia")
            .accessibilityAddTraits(.isImage)
    }
}
