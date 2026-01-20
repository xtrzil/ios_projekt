import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.backgroundLight
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        settingsListCard

                        referFriendCard

                        logoutButton

                        versionInfo

                        Spacer()
                            .frame(height: 100)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {}) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(AppColors.primaryDark)
                    }
                }
            }
        }
    }

    private var settingsListCard: some View {
        VStack(spacing: 0) {
            ForEach(viewModel.settingsItems) { item in
                NavigationLink(destination: destinationView(for: item.destination)) {
                    HStack(spacing: 16) {
                        Image(systemName: item.icon)
                            .font(.system(size: 20))
                            .foregroundColor(item.iconColor)
                            .frame(width: 30)

                        Text(item.title)
                            .font(AppFonts.body(16))
                            .foregroundColor(AppColors.textPrimary)

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 14))
                            .foregroundColor(AppColors.textSecondary)
                    }
                    .padding(.vertical, 16)
                    .padding(.horizontal, 16)
                }

                if item.id != viewModel.settingsItems.last?.id {
                    Divider()
                        .padding(.leading, 62)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppColors.cardBackground)
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
    }

    private var referFriendCard: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Refer a friend")
                    .font(AppFonts.headline(18))
                    .foregroundColor(AppColors.textPrimary)

                HStack(spacing: 8) {
                    Image(systemName: "gift.fill")
                        .foregroundColor(.green)

                    Text("50/referral")
                        .font(AppFonts.caption(12))
                        .foregroundColor(.green)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(Color.green.opacity(0.1))
                )
            }

            Spacer()

            HStack(spacing: -10) {
                ForEach(0..<3, id: \.self) { _ in
                    Circle()
                        .fill(AppColors.secondaryBeige)
                        .frame(width: 40, height: 40)
                        .overlay(
                            Image(systemName: "person.fill")
                                .foregroundColor(AppColors.primaryMedium)
                        )
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppColors.secondaryBeige.opacity(0.3))
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
    }

    private var logoutButton: some View {
        Button(action: {
            authViewModel.logout()
        }) {
            HStack {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.system(size: 18))

                Text("Log Out")
                    .font(AppFonts.body(16))
                    .fontWeight(.semibold)
            }
            .foregroundColor(.red)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.red.opacity(0.3), lineWidth: 1)
            )
        }
    }

    private var versionInfo: some View {
        Text(viewModel.appVersion)
            .font(AppFonts.caption(12))
            .foregroundColor(AppColors.textSecondary)
    }

    @ViewBuilder
    private func destinationView(for destination: SettingsViewModel.SettingsDestination) -> some View {
        switch destination {
        case .account:
            AccountSettingsView(user: viewModel.user)
        case .notifications:
            NotificationSettingsView(viewModel: viewModel)
        case .about:
            AboutView()
        }
    }
}

struct AccountSettingsView: View {
    let user: GitHubUser?

    var body: some View {
        ZStack {
            AppColors.backgroundLight
                .ignoresSafeArea()

            VStack(spacing: 20) {
                if let user = user {
                    AsyncImage(url: URL(string: user.avatarUrl)) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        Circle()
                            .fill(AppColors.secondaryBeige)
                    }
                    .frame(width: 100, height: 100)
                    .clipShape(Circle())

                    Text(user.name ?? user.login)
                        .font(AppFonts.headline(24))
                        .foregroundColor(AppColors.textPrimary)

                    Text("@\(user.login)")
                        .font(AppFonts.body(16))
                        .foregroundColor(AppColors.textSecondary)

                    VStack(spacing: 12) {
                        InfoRow(title: "Public Repos", value: "\(user.publicRepos)")
                        InfoRow(title: "Followers", value: "\(user.followers)")
                        InfoRow(title: "Following", value: "\(user.following)")
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(AppColors.cardBackground)
                    )
                } else {
                    Text("No user data available")
                        .foregroundColor(AppColors.textSecondary)
                }

                Spacer()
            }
            .padding()
        }
        .navigationTitle("Account")
    }
}

struct InfoRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .font(AppFonts.body(14))
                .foregroundColor(AppColors.textSecondary)

            Spacer()

            Text(value)
                .font(AppFonts.body(14))
                .fontWeight(.semibold)
                .foregroundColor(AppColors.textPrimary)
        }
    }
}

struct NotificationSettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel

    var body: some View {
        ZStack {
            AppColors.backgroundLight
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Toggle(isOn: $viewModel.notificationsEnabled) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Push Notifications")
                            .font(AppFonts.body(16))
                            .foregroundColor(AppColors.textPrimary)

                        Text("Get notified when your Golem needs attention")
                            .font(AppFonts.caption(12))
                            .foregroundColor(AppColors.textSecondary)
                    }
                }
                .tint(AppColors.primaryMedium)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(AppColors.cardBackground)
                )

                VStack(alignment: .leading, spacing: 12) {
                    Text("Refresh Interval")
                        .font(AppFonts.body(16))
                        .foregroundColor(AppColors.textPrimary)

                    Picker("Refresh Interval", selection: $viewModel.refreshInterval) {
                        ForEach(SettingsViewModel.RefreshInterval.allCases) { interval in
                            Text(interval.rawValue).tag(interval)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(AppColors.cardBackground)
                )

                Spacer()
            }
            .padding()
        }
        .navigationTitle("Notifications")
        .onChange(of: viewModel.notificationsEnabled) { _, _ in
            viewModel.saveSettings()
        }
        .onChange(of: viewModel.refreshInterval) { _, _ in
            viewModel.saveSettings()
        }
    }
}

struct AboutView: View {
    var body: some View {
        ZStack {
            AppColors.backgroundLight
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Image(systemName: "figure.wave")
                    .font(.system(size: 60))
                    .foregroundColor(AppColors.primaryMedium)

                Text("Gommit")
                    .font(AppFonts.title(32))
                    .foregroundColor(AppColors.textPrimary)

                Text("Your personal coding companion that keeps you motivated by tracking your GitHub activity.")
                    .font(AppFonts.body(14))
                    .foregroundColor(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                VStack(spacing: 16) {
                    Link(destination: URL(string: "https://github.com")!) {
                        HStack {
                            Image(systemName: "link")
                            Text("Visit GitHub")
                        }
                        .font(AppFonts.body(14))
                        .foregroundColor(AppColors.primaryMedium)
                    }

                    Text("Made with SwiftUI")
                        .font(AppFonts.caption(12))
                        .foregroundColor(AppColors.textSecondary)
                }

                Spacer()
            }
            .padding(.top, 40)
        }
        .navigationTitle("About")
    }
}

#Preview {
    SettingsView()
        .environmentObject(AuthViewModel())
}
