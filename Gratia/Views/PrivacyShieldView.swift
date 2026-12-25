import SwiftUI

struct PrivacyShieldView: View {
    var body: some View {
        ZStack {
            GratiaTheme.background

            GratiaLogoView(maxWidth: 260)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Gratia")
    }
}
