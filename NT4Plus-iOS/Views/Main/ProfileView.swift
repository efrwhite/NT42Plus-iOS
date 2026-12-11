import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var session: DemoSession
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
            VStack(spacing: 32) {
                Text("Profile")
                    .font(.largeTitle).bold()
                    .foregroundStyle(AppTheme.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 20)
                
                HStack(alignment: .top) {
                    
                    VStack(alignment: .leading, spacing: 14) {
                        Text(session.name)
                            .font(.title).bold()
                            .foregroundStyle(AppTheme.textPrimary)
                        Text(session.email)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "person.crop.circle.fill") // Replace with Image("your_asset_name") for a custom photo
                        .resizable()
                        .scaledToFill()
                        .frame(width: 70, height: 70)
                        .foregroundStyle(AppTheme.textPrimary) // Only needed if using a systemImage icon
                        .clipShape(Circle())
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            
            
            VStack(spacing: 14) {
                NavigationLink { ProfileInformationView(title: "Community Guidelines", detail: "Be respectful and protect other participants' privacy. This is an offline community preview.") } label: { optionRow(title: "Community Guidelines", icon: "book.closed") }
                    .buttonStyle(.plain)
                NavigationLink { ProfileInformationView(title: "Contact Study Team", detail: "Study team contact information is not connected in this mock demo.") } label: { optionRow(title: "Contact Study Team", icon: "envelope") }
                    .buttonStyle(.plain)
                NavigationLink { ProfileSettingsView() } label: { optionRow(title: "Settings", icon: "gearshape") }
                    .buttonStyle(.plain)
                Button("Log Out", role: .destructive) { session.signOut() }
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            
            }
            .padding(.horizontal, 24)
        }
        .background(AppTheme.background.ignoresSafeArea())
    }
    
    private func optionRow(title: String, icon: String) -> some View {
        ParticipantCard(symbol: icon, title: title)
    }
}

private struct ProfileInformationView: View {
    let title: String
    let detail: String
    var body: some View {
        ScrollView {
            Text(detail).frame(maxWidth: .infinity, alignment: .leading).padding()
        }
        .background(AppTheme.background)
        .navigationTitle(title)
    }
}

private struct ProfileSettingsView: View {
    @AppStorage(AppAppearance.storageKey) private var appearanceRawValue = AppAppearance.system.rawValue

    private var selectedAppearance: AppAppearance {
        AppAppearance(rawValue: appearanceRawValue) ?? .system
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Appearance")
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
                    .padding(.horizontal, 4)

                VStack(spacing: 0) {
                    ForEach(Array(AppAppearance.allCases.enumerated()), id: \.element.id) { index, option in
                        Button {
                            appearanceRawValue = option.rawValue
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: option.systemImage)
                                    .font(.title3)
                                    .foregroundStyle(AppTheme.primary)
                                    .frame(width: 28)

                                Text(option.label)
                                    .font(.body)
                                    .foregroundStyle(AppTheme.textPrimary)

                                Spacer()

                                if selectedAppearance == option {
                                    Image(systemName: "checkmark")
                                        .font(.body.weight(.semibold))
                                        .foregroundStyle(AppTheme.primary)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(selectedAppearance == option ? .isSelected : [])

                        if index < AppAppearance.allCases.count - 1 {
                            Divider()
                                .overlay(AppTheme.border)
                                .padding(.leading, 58)
                        }
                    }
                }
                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 18))
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Settings")
    }
}

#Preview { NavigationStack { ProfileView() }.environmentObject(DemoSession()) }
