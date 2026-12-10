import SwiftUI

struct WelcomeView: View {
    var onRegister: () -> Void
    var onLogin: () -> Void

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            GeometryReader { geometry in
                ScrollView {
                    VStack(spacing: 0) {
                        Spacer(minLength: 24)

                        Image("AppLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 200, height: 200)
                            .accessibilityHidden(true)

                        Image("WelcomeTitle")
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 300)
                            .padding(.horizontal, 24)
                            .padding(.top, 20)
                            .accessibilityLabel("Nourish for Two")
                            .accessibilityAddTraits(.isHeader)

                        Spacer(minLength: 24)

                        VStack(spacing: 14) {
                            Button("Register", action: onRegister)
                                .buttonStyle(SecondaryButtonStyle())

                            Button("Log In", action: onLogin)
                                .buttonStyle(PrimaryButtonStyle())
                        }
                        .padding(.horizontal, 28)
                        .padding(.bottom, 40)
                    }
                    .frame(maxWidth: .infinity, minHeight: geometry.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
    }
}

#Preview {
    WelcomeView(onRegister: {}, onLogin: {})
}
