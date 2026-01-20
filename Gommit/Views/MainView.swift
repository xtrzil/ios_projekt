import SwiftUI

struct MainView: View {
    @StateObject private var viewModel = GolemViewModel()
    @State private var isAnimating = false

    var body: some View {
        ZStack {
            AppColors.backgroundLight
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    headerSection

                    golemSection

                    statisticsSection

                    moodSection

                    Spacer()
                        .frame(height: 100)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
            }
            .refreshable {
                await viewModel.forceRefresh()
            }
        }
        .task {
            await viewModel.refreshData()
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(viewModel.greeting)
                .font(AppFonts.title(28))
                .foregroundColor(AppColors.primaryDark)

            Text(viewModel.subtitle)
                .font(AppFonts.body(16))
                .foregroundColor(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var golemSection: some View {
        ZStack {
            backgroundIllustration

            VStack(spacing: 0) {
                healthIndicator
                    .offset(y: 20)

                GolemCharacterView(mood: viewModel.golemState.mood)
                    .frame(width: 200, height: 200)
                    .scaleEffect(isAnimating ? 1.02 : 1.0)
                    .animation(
                        .easeInOut(duration: 2.0).repeatForever(autoreverses: true),
                        value: isAnimating
                    )
                    .onAppear {
                        isAnimating = true
                    }
            }
        }
        .frame(height: 300)
    }

    private var backgroundIllustration: some View {
        ZStack {
            Image(systemName: "cloud.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 50, height: 30)
                .foregroundColor(.white)
                .offset(x: -100, y: -80)

            Image(systemName: "cloud.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 70, height: 40)
                .foregroundColor(.white)
                .offset(x: 80, y: -60)

            Ellipse()
                .fill(
                    LinearGradient(
                        colors: [Color.green.opacity(0.6), Color.green.opacity(0.3)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 300, height: 100)
                .offset(y: 100)
        }
    }

    private var healthIndicator: some View {
        ZStack {
            Circle()
                .stroke(AppColors.secondaryBeige, lineWidth: 8)
                .frame(width: 100, height: 100)

            Circle()
                .trim(from: 0, to: viewModel.golemState.healthPercentage)
                .stroke(
                    AppColors.primaryMedium,
                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                )
                .frame(width: 100, height: 100)
                .rotationEffect(.degrees(-90))

            Text(viewModel.golemState.healthDisplay)
                .font(AppFonts.headline(18))
                .foregroundColor(AppColors.primaryDark)
        }
    }

    private var statisticsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Statistics")
                    .font(AppFonts.headline(18))
                    .foregroundColor(AppColors.textPrimary)

                Spacer()

                Text("Change")
                    .font(AppFonts.caption(12))
                    .foregroundColor(AppColors.textSecondary)
            }

            WeeklyBarChart(golemState: viewModel.golemState)
                .frame(height: 80)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppColors.cardBackground)
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
    }

    private var moodSection: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Mood")
                    .font(AppFonts.caption(12))
                    .foregroundColor(AppColors.textSecondary)

                Text(viewModel.golemState.mood.rawValue)
                    .font(AppFonts.headline(24))
                    .foregroundColor(AppColors.textPrimary)

                Text(viewModel.golemState.mood.message)
                    .font(AppFonts.caption(12))
                    .foregroundColor(AppColors.textSecondary)
                    .lineLimit(3)
            }

            Spacer()

            Text(viewModel.golemState.mood.emoji)
                .font(.system(size: 50))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppColors.cardBackground)
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
    }
}

struct GolemCharacterView: View {
    let mood: GolemMood

    var body: some View {
        ZStack {
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [.white, AppColors.secondaryBeige.opacity(0.5)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 100, height: 140)

            VStack(spacing: 12) {
                HStack(spacing: 24) {
                    eyeView
                    eyeView
                }

                mouthView
            }
            .offset(y: -10)

            Circle()
                .fill(AppColors.primaryMedium.opacity(0.3))
                .frame(width: 15, height: 15)
                .offset(x: 25, y: 10)

            HStack(spacing: 80) {
                armView
                armView
            }
            .offset(y: 20)
        }
    }

    private var eyeView: some View {
        Circle()
            .fill(AppColors.primaryDark)
            .frame(width: 14, height: mood == .sleeping ? 4 : 14)
            .animation(.easeInOut(duration: 0.3), value: mood)
    }

    private var mouthView: some View {
        Group {
            switch mood {
            case .happy, .excited:
                Capsule()
                    .fill(AppColors.primaryDark.opacity(0.3))
                    .frame(width: 25, height: 10)
            case .sad:
                Capsule()
                    .fill(AppColors.primaryDark.opacity(0.3))
                    .frame(width: 15, height: 8)
                    .rotationEffect(.degrees(180))
            case .sleeping:
                Text("z z z")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(AppColors.primaryMedium)
            case .neutral:
                Capsule()
                    .fill(AppColors.primaryDark.opacity(0.3))
                    .frame(width: 20, height: 6)
            }
        }
    }

    private var armView: some View {
        Capsule()
            .fill(
                LinearGradient(
                    colors: [.white, AppColors.secondaryBeige.opacity(0.5)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: 20, height: 60)
    }
}

struct WeeklyBarChart: View {
    let golemState: GolemState
    let days = ["S", "S", "M", "T", "W", "T", "F"]

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(0..<7, id: \.self) { index in
                VStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(AppColors.primaryMedium)
                        .frame(width: 30, height: CGFloat.random(in: 20...60))

                    Text(days[index])
                        .font(AppFonts.caption(10))
                        .foregroundColor(AppColors.textSecondary)
                }
            }
        }
    }
}

#Preview {
    MainView()
}
