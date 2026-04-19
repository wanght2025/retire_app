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
    @State private var ambientMotion = false
    @State private var contentPulse = false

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
        .onAppear {
            withAnimation(.easeInOut(duration: 4.2).repeatForever(autoreverses: true)) {
                ambientMotion = true
            }
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                contentPulse = true
            }
        }
    }

    private var animatedBackground: some View {
        ZStack {
            AppTheme.pageGradient
            .ignoresSafeArea()

            Circle()
                .fill(AppTheme.primarySoft.opacity(0.7))
                .blur(radius: 12)
                .frame(width: 270)
                .offset(x: ambientMotion ? -110 : -150, y: ambientMotion ? -200 : -240)

            Circle()
                .fill(AppTheme.accent.opacity(0.12))
                .blur(radius: 8)
                .frame(width: 220)
                .offset(x: ambientMotion ? 120 : 155, y: ambientMotion ? 230 : 270)

            RoundedRectangle(cornerRadius: 44, style: .continuous)
                .fill(Color.white.opacity(0.38))
                .frame(width: 180, height: 180)
                .rotationEffect(.degrees(ambientMotion ? 16 : 4))
                .offset(x: 145, y: -250)
        }
    }

    private var topProgress: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("RetireProgress", systemImage: "sparkles")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Color.white.opacity(0.72))
                    .clipShape(Capsule())
                Spacer()
                Text(stepIndex < totalQuestionCount ? "第 \(stepIndex + 1) / \(totalQuestionCount) 题" : "结果页")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(AppTheme.mutedText)
            }

            Text(stepIndex < totalQuestionCount ? "把退休这件事，问得轻一点" : "先看一眼你的退休底稿")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.ink)

            Text(stepIndex < totalQuestionCount ? "不用一次填很多，我们一题一题来。" : "这是根据你刚才的回答得出的初步结论。")
                .font(.subheadline)
                .foregroundStyle(AppTheme.mutedText)

            ProgressBar(value: progressValue)
        }
        .appGlassCardStyle()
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
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Text(stepMood)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(AppTheme.accentSoft.opacity(0.95))
                    .foregroundStyle(AppTheme.primary)
                    .clipShape(Capsule())
                Spacer()
                Image(systemName: stepSymbol)
                    .font(.title3)
                    .foregroundStyle(AppTheme.primary.opacity(0.85))
                    .scaleEffect(contentPulse ? 1.06 : 0.96)
            }

            Text(title)
                .font(.system(size: 31, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.ink)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(AppTheme.mutedText)
            content()
            quickHints
        }
        .appGlassCardStyle()
    }

    private func numberField(_ placeholder: String, text: Binding<String>, keyboard: UIKeyboardType) -> some View {
        TextField(placeholder, text: text)
            .keyboardType(keyboard)
            .font(.system(size: 26, weight: .semibold, design: .rounded))
            .foregroundStyle(AppTheme.ink)
            .padding(.horizontal, 18)
            .padding(.vertical, 18)
            .background(Color.white.opacity(0.92))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(AppTheme.divider, lineWidth: 1)
            )
    }

    private var resultView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("这是你的初步结果")
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(AppTheme.accentSoft)
                .foregroundStyle(AppTheme.primary)
                .clipShape(Capsule())

            Text(resultHeadline)
                .font(.system(size: 31, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.ink)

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
        .appGlassCardStyle()
    }

    private var footerActions: some View {
        VStack(spacing: 10) {
            if stepIndex < totalQuestionCount {
                Button(stepIndex == totalQuestionCount - 1 ? "查看我的答案" : "下一题") {
                    moveToNext()
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.primary)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .controlSize(.large)
                .disabled(!canMoveNext)
            } else {
                Button("生成我的退休结果") {
                    createInitialData()
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.primary)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .controlSize(.large)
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

    private var stepMood: String {
        switch stepIndex {
        case 0: "先暖个场"
        case 1: "建立时间感"
        case 2, 3, 4: "盘点资金"
        case 5: "生活尺度"
        case 6: "推进节奏"
        default: "结果出炉"
        }
    }

    private var stepSymbol: String {
        switch stepIndex {
        case 0: "person.crop.circle"
        case 1: "calendar"
        case 2: "building.columns"
        case 3: "chart.line.uptrend.xyaxis"
        case 4: "banknote"
        case 5: "bag"
        case 6: "arrow.up.forward.circle"
        default: "flag.checkered"
        }
    }

    @ViewBuilder
    private var quickHints: some View {
        if stepIndex >= 2 && stepIndex <= 6 {
            HStack(spacing: 10) {
                hintChip("可后面再改")
                if stepIndex == 6 {
                    hintChip("不知道就先填 0")
                } else if stepIndex == 5 {
                    hintChip("先填一个大概值")
                } else {
                    hintChip("大致金额就够了")
                }
            }
        }
    }

    private func hintChip(_ title: String) -> some View {
        Text(title)
            .font(.caption.weight(.medium))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.9))
            .foregroundStyle(AppTheme.mutedText)
            .clipShape(Capsule())
    }

    private var resultHeadline: String {
        if progress >= 1 {
            "你已经摸到退休线了"
        } else if progress >= 0.6 {
            "离想退休的状态，已经不远"
        } else {
            "你的退休地图，已经有轮廓了"
        }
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
