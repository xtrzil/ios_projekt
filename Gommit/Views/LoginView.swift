import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showError = false

    var body: some View {
        ZStack {
            AppColors.backgroundLight
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                headerSection

                Spacer()

                illustrationSection

                Spacer()

                loginCard

                Spacer()
                    .frame(height: 40)
            }
        }
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(authViewModel.error ?? "An unknown error occurred")
        }
        .onChange(of: authViewModel.error) { _, newValue in
            showError = newValue != nil
        }
    }

    private var headerSection: some View {
        Text("Your personal golem")
            .font(AppFonts.title(32))
            .foregroundColor(AppColors.primaryMedium)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 40)
    }

    private var illustrationSection: some View {
        ZStack {
            Image(systemName: "cloud.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 60, height: 40)
                .foregroundColor(.white)
                .offset(x: -80, y: -100)

            Image(systemName: "cloud.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 50)
                .foregroundColor(.white)
                .offset(x: 100, y: -80)

            GolemPlaceholderView()
                .frame(width: 200, height: 200)
        }
        .frame(height: 250)
    }

    private var loginCard: some View {
        VStack(spacing: 16) {
            Text("Keep your Golem alive\nwith ")
                .font(AppFonts.headline(24))
                .foregroundColor(AppColors.textPrimary)
            +
            Text("code.")
                .font(AppFonts.headline(24))
                .fontWeight(.black)
                .foregroundColor(AppColors.textPrimary)

            Text("Manage your GitHub productivity and take care of your pet so that your commit schedules stay regular.")
                .font(AppFonts.caption(14))
                .foregroundColor(AppColors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)

            Button(action: {
                Task {
                    await authViewModel.login(presentationAnchor: ASPresentationAnchor())
                }
            }) {
                HStack(spacing: 12) {
                    Image(systemName: "link")
                        .font(.system(size: 20))

                    Text("Continue with github")
                        .font(AppFonts.body(16))
                        .fontWeight(.semibold)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(AppColors.buttonBackground)
                .cornerRadius(25)
            }
            .disabled(authViewModel.isLoading)
            .padding(.horizontal, 20)
            .padding(.top, 10)

            HStack(spacing: 4) {
                Text("Don't have an account?")
                    .font(AppFonts.caption(12))
                    .foregroundColor(AppColors.textSecondary)

                Button("Sign up") {
                    if let url = URL(string: "https://github.com/signup") {
                        UIApplication.shared.open(url)
                    }
                }
                .font(AppFonts.caption(12))
                .fontWeight(.semibold)
                .foregroundColor(AppColors.textPrimary)
            }

            Text("By registering, you have agreed to our terms of service and privacy policy.")
                .font(AppFonts.caption(10))
                .foregroundColor(AppColors.textSecondary.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .padding(.vertical, 30)
        .padding(.horizontal, 20)
        .background(
            RoundedRectangle(cornerRadius: 30)
                .fill(AppColors.secondaryBeige.opacity(0.5))
        )
        .padding(.horizontal, 20)
    }
}

struct GolemPlaceholderView: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [.white, AppColors.secondaryBeige],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 120, height: 120)

            VStack(spacing: 8) {
                HStack(spacing: 20) {
                    Circle()
                        .fill(AppColors.primaryDark)
                        .frame(width: 12, height: 12)

                    Circle()
                        .fill(AppColors.primaryDark)
                        .frame(width: 12, height: 12)
                }

                Capsule()
                    .fill(AppColors.primaryDark.opacity(0.3))
                    .frame(width: 20, height: 8)
            }
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthViewModel())
}
