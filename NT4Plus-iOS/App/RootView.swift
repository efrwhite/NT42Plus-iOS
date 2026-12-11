import SwiftUI

enum AuthRoute: Hashable { case login, register }

struct RootView: View {
    @AppStorage(AppAppearance.storageKey) private var appearanceRawValue = AppAppearance.system.rawValue
    @StateObject private var session = DemoSession()
    @State private var showSplash = true
    @State private var path: [AuthRoute] = []

    private var selectedAppearance: AppAppearance {
        AppAppearance(rawValue: appearanceRawValue) ?? .system
    }

    var body: some View {
        Group {
            if showSplash {
                SplashView { showSplash = false }
            } else if session.isAuthenticated {
                MainTabView()
            } else {
                NavigationStack(path: $path) {
                    WelcomeView(onRegister: { path.append(.register) }, onLogin: { path.append(.login) })
                        .navigationDestination(for: AuthRoute.self) { route in
                            switch route {
                            case .login:
                                LoginView(onSuccess: { email in
                                    path = []
                                })
                            case .register:
                                RegistrationView(onSuccess: { first, last, email in
                                    path = [.login]
                                })
                            }
                        }
                }
                .tint(AppTheme.primary)
            }
        }
        .environmentObject(session)
        .preferredColorScheme(selectedAppearance.colorScheme)
        .alert("Nourish for Two", isPresented: Binding(get: { session.notice != nil }, set: { if !$0 { session.notice = nil } })) {
            Button("OK") { session.notice = nil }
        } message: { Text(session.notice ?? "") }
    }
}

#Preview { RootView() }
