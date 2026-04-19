import SwiftUI

struct HomeView: View {
    let profile: UserProfile
    let planning: PlanningSettings
    let assets: [AssetSnapshot]
    
    private var includedAssets: Double {
        RetirementCalculator.recommendedAssetsTotal(from: assets)
    }
    
    private var cautiousAssets: Double {
        RetirementCalculator.cautiousAssetsTotal(from: assets)
    }
    
    private var targetAmount: Double {
        RetirementCalculator.targetAmount(from: planning)
    }
    
    private var progress: Double {
        RetirementCalculator.progress(assets: includedAssets, target: targetAmount)
    }
    
    private var monthsToRetirement: Int? {
        RetirementCalculator.monthsToRetirement(
            currentAssets: includedAssets,
            monthlyContribution: planning.monthlyNewContribution,
            targetAmount: targetAmount
        )
    }
    
    private var currentYear: Int {
        Calendar.current.component(.year, from: .now)
    }
    
    private var statutoryYear: Int {
        currentYear + max(profile.statutoryRetirementAge - profile.age, 0)
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                progressCard
                retirementTimeCard
                statutoryCard
                assetCard
                progressChangeCard
            }
            .padding(20)
        }
        .background(AppTheme.background)
        .navigationTitle("退休进度")
        .navigationBarTitleDisplayMode(.large)
    }
    
    private var progressCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("退休进度")
                        .font(.headline)
                        .foregroundStyle(Color.white.opacity(0.88))
                    Text(progress.asPercent())
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text(progressSubtitle)
                        .font(.subheadline)
                        .foregroundStyle(Color.white.opacity(0.78))
                }
                Spacer()
                Text("4% 年支取")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.16))
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
            }

            ProgressBar(value: progress)

            VStack(spacing: 12) {
                heroStatRow(label: "当前可退休资金", value: includedAssets.asRMB())
                heroStatRow(label: "目标退休资金", value: targetAmount.asRMB())
                heroStatRow(label: "距离目标还差", value: max(targetAmount - includedAssets, 0).asRMB())
            }
        }
        .padding(22)
        .background(AppTheme.heroGradient)
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .shadow(color: AppTheme.primary.opacity(0.18), radius: 24, x: 0, y: 12)
    }
    
    private var retirementTimeCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("预计财务退休时间")
                .font(.headline)
            if let monthsToRetirement {
                let years = monthsToRetirement / 12
                let yearLabel = RetirementCalculator.financialRetirementYear(currentYear: currentYear, monthsToRetirement: monthsToRetirement) ?? currentYear
                Text("\(yearLabel)年")
                    .font(.title.bold())
                    .foregroundStyle(AppTheme.primary)
                Text(years > 0 ? "约 \(years) 年后达到" : "你已经达到财务退休条件")
                    .foregroundStyle(AppTheme.mutedText)
            } else {
                Text("暂时无法达到")
                    .font(.title.bold())
                    .foregroundStyle(AppTheme.warning)
                Text("当前主要受每月退休储备不足影响。")
                    .foregroundStyle(AppTheme.mutedText)
            }
        }
        .appCardStyle()
    }

    private func heroStatRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(Color.white.opacity(0.78))
            Spacer()
            Text(value)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
        }
        .font(.subheadline)
    }

    private var progressSubtitle: String {
        if progress >= 1 {
            "你已经达到财务退休条件"
        } else if progress >= 0.7 {
            "继续保持，已经很接近了"
        } else if progress >= 0.35 {
            "方向是对的，正在稳定推进"
        } else {
            "现在开始，也完全来得及"
        }
    }
    
    private var statutoryCard: some View {
        let retirementYear = RetirementCalculator.financialRetirementYear(currentYear: currentYear, monthsToRetirement: monthsToRetirement)
        let retireBeforeStatutory = (retirementYear ?? .max) <= statutoryYear
        
        return VStack(alignment: .leading, spacing: 12) {
            Text("法定退休年龄对照")
                .font(.headline)
            StatRow(label: "法定退休年份", value: "\(statutoryYear)年")
            StatRow(label: "财务退休年份", value: retirementYear.map { "\($0)年" } ?? "暂时无法达到")
            Text(retireBeforeStatutory ? "你有机会在法定退休年龄前达到财务退休。" : "按当前节奏，你可能需要工作到法定退休年龄之后。")
                .foregroundStyle(retireBeforeStatutory ? AppTheme.accent : AppTheme.warning)
        }
        .appCardStyle()
    }
    
    private var assetCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("资金构成")
                .font(.headline)
            StatRow(label: "已计入总额", value: includedAssets.asRMB())
            StatRow(label: "谨慎计入展示", value: cautiousAssets.asRMB())
            ForEach(assetBreakdown, id: \.title) { item in
                StatRow(label: item.title, value: item.amount.asRMB())
            }
        }
        .appCardStyle()
    }
    
    private var progressChangeCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("最近的进度变化")
                .font(.headline)
            Text("本月退休储备")
                .foregroundStyle(AppTheme.mutedText)
            Text(planning.monthlyNewContribution.asRMB())
                .font(.title2.bold())
                .foregroundStyle(AppTheme.primary)
        }
        .appCardStyle()
    }
    
    private var assetBreakdown: [(title: String, amount: Double)] {
        [
            ("银行储蓄", assets.filter { [.checking, .timeDeposit].contains($0.category) }.reduce(0) { $0 + $1.amount }),
            ("股票和基金", assets.filter { [.stocks, .etf, .publicFunds, .bonds].contains($0.category) }.reduce(0) { $0 + $1.amount }),
            ("其他资金", assets.filter { [.moneyMarket, .brokerCash].contains($0.category) }.reduce(0) { $0 + $1.amount })
        ]
        .filter { $0.amount > 0 }
    }
}
