import SwiftUI
import SwiftData

struct OnboardingFlowView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var age = ""
    @State private var gender: Gender = .male
    @State private var cashSavings = ""
    @State private var investments = ""
    @State private var otherLiquidAssets = ""
    @State private var monthlySpending = ""
    @State private var monthlyContribution = ""

    @State private var stepIndex = 0
    @State private var slideFromTrailing = true

    private let totalQuestionCount = 7

    var body: some View {
        ZStack {
            animatedBackground

            VStack(spacing: 18) {
                topProgress
                questionCard
                footerActions
            }
            .padding(20)
        }
    }

    private var animatedBackground: some View {
        ZStack {
            LinearGradient(
                colors: [AppTheme.background, AppTheme.primarySoft.opacity(0.5)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(AppTheme.primarySoft.opacity(0.45))
                .frame(width: 260)
                .offset(x: -130, y: -220)

            Circle()
                .fill(AppTheme.accent.opacity(0.1))
                .frame(width: 220)
                .offset(x: 130, y: 260)
        }
    }

    private var topProgress: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(stepIndex < totalQuestionCount ? "一步一步来，很快就能看到结果" : "你的初步退休答案")
                .font(.headline)
                .foregroundStyle(AppTheme.primary)

            ProgressView(value: progressValue)
                .tint(AppTheme.accent)

            Text(stepIndex < totalQuestionCount ? "第 \(stepIndex + 1) / \(totalQuestionCount) 题" : "结果页")
                .font(.footnote)
                .foregroundStyle(AppTheme.mutedText)
        }
    }

    @ViewBuilder
    private var questionCard: some View {
        Group {
            switch stepIndex {
            case 0:
                questionContainer(
                    title: "先认识你一下",
                    subtitle: "你平时按哪个法定退休规则参考？"
                ) {
                    Picker("性别", selection: $gender) {
                        ForEach(Gender.allCases) { item in
                            Text(item.displayName).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            case 1:
                questionContainer(
                    title: "你现在几岁了？",
                    subtitle: "用于对照法定退休年龄，不会影响你的资产录入。"
                ) {
                    numberField("例如 32", text: $age, keyboard: .numberPad)
                }
            case 2:
                questionContainer(
                    title: "你现在有多少银行储蓄？",
                    subtitle: "包括活期、定期等可较快支取的银行存款。"
                ) {
                    numberField("例如 200000", text: $cashSavings, keyboard: .decimalPad)
                }
            case 3:
                questionContainer(
                    title: "你的股票和基金大概有多少？",
                    subtitle: "填写你当前能快速卖出或赎回的部分。"
                ) {
                    numberField("例如 350000", text: $investments, keyboard: .decimalPad)
                }
            case 4:
                questionContainer(
                    title: "还有其他可快速变现资金吗？",
                    subtitle: "比如货币基金、券商现金，没有可留空。"
                ) {
                    numberField("可选，默认 0", text: $otherLiquidAssets, keyboard: .decimalPad)
                }
            case 5:
                questionContainer(
                    title: "退休后你每月预计支出多少？",
                    subtitle: "这个数字会决定你的目标退休资金。"
                ) {
                    numberField("例如 12000", text: $monthlySpending, keyboard: .decimalPad)
                }
            case 6:
                questionContainer(
                    title: "你每月能为退休固定存下多少钱？",
                    subtitle: "我们称为“每月退休储备”，可填 0。"
                ) {
                    numberField("例如 6000，默认 0", text: $monthlyContribution, keyboard: .decimalPad)
                }
            default:
                resultView
            }
        }
        .id(stepIndex)
        .transition(
            .asymmetric(
                insertion: .move(edge: slideFromTrailing ? .trailing : .leading).combined(with: .opacity),
                removal: .move(edge: slideFromTrailing ? .leading : .trailing).combined(with: .opacity)
            )
        )
        .animation(.spring(response: 0.35, dampingFraction: 0.9), value: stepIndex)
    }

    private func questionContainer<Content: View>(
        title: String,
        subtitle: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(AppTheme.primary)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(AppTheme.mutedText)
            content()
        }
        .appCardStyle()
    }

    private func numberField(_ placeholder: String, text: Binding<String>, keyboard: UIKeyboardType) -> some View {
        TextField(placeholder, text: text)
            .keyboardType(keyboard)
            .padding(14)
            .background(AppTheme.background)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var resultView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("这是你的初步结果")
                .font(.title3.bold())
                .foregroundStyle(AppTheme.primary)

            StatRow(label: "当前可退休资金", value: currentAssets.asRMB())
            StatRow(label: "目标退休资金", value: targetAmount.asRMB())
            StatRow(label: "退休进度", value: progress.asPercent())
            StatRow(label: "每月退休储备", value: monthlyContributionValue.asRMB())

            if let monthsToRetirement {
                let year = RetirementCalculator.financialRetirementYear(
                    currentYear: Calendar.current.component(.year, from: .now),
                    monthsToRetirement: monthsToRetirement
                ) ?? Calendar.current.component(.year, from: .now)
                Text("按当前节奏，预计在 \(year) 年达到财务退休。")
                    .foregroundStyle(AppTheme.primary)
            } else {
                Text("按当前节奏暂时无法达到目标，可提高每月退休储备或降低退休后月支出。")
                    .foregroundStyle(AppTheme.warning)
            }
        }
        .appCardStyle()
    }

    private var footerActions: some View {
        VStack(spacing: 10) {
            if stepIndex < totalQuestionCount {
                Button(stepIndex == totalQuestionCount - 1 ? "查看我的答案" : "下一题") {
                    moveToNext()
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.primary)
                .disabled(!canMoveNext)
            } else {
                Button("生成我的退休结果") {
                    createInitialData()
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.primary)
            }

            HStack {
                if stepIndex > 0 && stepIndex < totalQuestionCount {
                    Button("上一题") {
                        moveBack()
                    }
                    .buttonStyle(.bordered)
                }

                if stepIndex == totalQuestionCount {
                    Button("重新回答问题") {
                        resetAnswers()
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }

    private var progressValue: Double {
        Double(min(stepIndex + 1, totalQuestionCount + 1)) / Double(totalQuestionCount + 1)
    }

    private var canMoveNext: Bool {
        switch stepIndex {
        case 1: Int(age) != nil
        case 5: Double(monthlySpending) != nil
        default: true
        }
    }

    private var currentAssets: Double {
        (Double(cashSavings) ?? 0) + (Double(investments) ?? 0) + (Double(otherLiquidAssets) ?? 0)
    }

    private var monthlyContributionValue: Double {
        Double(monthlyContribution) ?? 0
    }

    private var targetAmount: Double {
        let spending = Double(monthlySpending) ?? 0
        return spending > 0 ? (spending * 12 / 0.04) : 0
    }

    private var progress: Double {
        RetirementCalculator.progress(assets: currentAssets, target: targetAmount)
    }

    private var monthsToRetirement: Int? {
        RetirementCalculator.monthsToRetirement(
            currentAssets: currentAssets,
            monthlyContribution: monthlyContributionValue,
            targetAmount: targetAmount
        )
    }

    private func moveToNext() {
        guard canMoveNext else { return }
        slideFromTrailing = true
        withAnimation {
            stepIndex += 1
        }
    }

    private func moveBack() {
        slideFromTrailing = false
        withAnimation {
            stepIndex -= 1
        }
    }

    private func resetAnswers() {
        age = ""
        gender = .male
        cashSavings = ""
        investments = ""
        otherLiquidAssets = ""
        monthlySpending = ""
        monthlyContribution = ""
        slideFromTrailing = false
        withAnimation {
            stepIndex = 0
        }
    }

    private func createInitialData() {
        let profile = UserProfile(age: Int(age) ?? 30, gender: gender)
        let planning = PlanningSettings(
            monthlyRetirementSpending: Double(monthlySpending) ?? 0,
            monthlyNewContribution: Double(monthlyContribution) ?? 0,
            withdrawalRate: 0.04
        )

        let seedAssets: [(AssetCategory, String)] = [
            (.checking, cashSavings),
            (.stocks, investments),
            (.moneyMarket, otherLiquidAssets)
        ]

        modelContext.insert(profile)
        modelContext.insert(planning)

        for (category, rawValue) in seedAssets {
            let amount = Double(rawValue) ?? 0
            if amount > 0 {
                modelContext.insert(AssetSnapshot(category: category, amount: amount))
            }
        }
    }
}
