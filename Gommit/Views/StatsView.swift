import SwiftUI

struct StatsView: View {
    @StateObject private var viewModel = StatsViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.backgroundLight
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        lastCommitCard

                        coinsCard

                        graphsCard

                        Spacer()
                            .frame(height: 100)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
                .refreshable {
                    await viewModel.refreshStats()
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
        .task {
            await viewModel.refreshStats()
        }
    }

    private var lastCommitCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Last commit")
                    .font(AppFonts.headline(18))
                    .foregroundColor(AppColors.textPrimary)

                Spacer()

                if let info = viewModel.lastCommitInfo {
                    HStack(spacing: 8) {
                        Text(info.language ?? "")
                            .font(AppFonts.caption(12))
                            .foregroundColor(AppColors.textSecondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(AppColors.secondaryBeige.opacity(0.5))
                            )

                        Text(viewModel.formattedLastCommitDate)
                            .font(AppFonts.caption(12))
                            .foregroundColor(AppColors.textSecondary)

                        Image(systemName: "chevron.right")
                            .font(.system(size: 12))
                            .foregroundColor(AppColors.textSecondary)
                    }
                }
            }

            HStack {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(AppColors.primaryMedium)

                Text("\(viewModel.stats.totalCommits) commits")
                    .font(AppFonts.body(16))
                    .foregroundColor(AppColors.textPrimary)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppColors.cardBackground)
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
    }

    private var coinsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Coins")
                    .font(AppFonts.headline(18))
                    .foregroundColor(AppColors.textPrimary)

                Spacer()

                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.yellow, Color.orange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 40, height: 40)
                    .overlay(
                        Text("$")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                    )
            }

            Text("You can visit shop and buy some accessories")
                .font(AppFonts.caption(12))
                .foregroundColor(AppColors.textSecondary)

            HStack {
                Image(systemName: "dollarsign.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.orange)

                Text("\(viewModel.stats.coins) robs")
                    .font(AppFonts.body(16))
                    .foregroundColor(AppColors.textPrimary)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppColors.cardBackground)
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
    }

    private var graphsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Graphs")
                .font(AppFonts.headline(18))
                .foregroundColor(AppColors.textPrimary)

            ContributionGraphView(contributions: viewModel.weeklyContributions, maxValue: viewModel.maxWeeklyContribution)
                .frame(height: 100)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppColors.cardBackground)
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
    }
}

struct ContributionGraphView: View {
    let contributions: [ContributionDay]
    let maxValue: Int
    let days = ["S", "S", "M", "T", "W", "T", "F"]

    var body: some View {
        HStack(alignment: .bottom, spacing: 12) {
            ForEach(0..<7, id: \.self) { index in
                VStack(spacing: 8) {
                    let height = contributions.indices.contains(index) ?
                        CGFloat(contributions[index].contributionCount) / CGFloat(max(maxValue, 1)) * 60 : 0

                    RoundedRectangle(cornerRadius: 4)
                        .fill(height > 0 ? AppColors.primaryMedium : AppColors.secondaryBeige)
                        .frame(width: 35, height: max(height, 10))

                    Text(days[index])
                        .font(AppFonts.caption(12))
                        .foregroundColor(AppColors.textSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    StatsView()
}
