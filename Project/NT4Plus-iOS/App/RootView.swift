import SwiftUI

enum AuthRoute: Hashable { case login, register }

struct RootView: View {
    @StateObject private var session = DemoSession()
    @State private var showSplash = true
    @State private var path: [AuthRoute] = []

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
        .preferredColorScheme(.light)
        .alert("Nourish for Two", isPresented: Binding(get: { session.notice != nil }, set: { if !$0 { session.notice = nil } })) {
            Button("OK") { session.notice = nil }
        } message: { Text(session.notice ?? "") }
    }
}

#Preview { RootView() }
