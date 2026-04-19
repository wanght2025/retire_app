import SwiftUI

struct SimulationView: View {
    let profile: UserProfile
    let planning: PlanningSettings
    let assets: [AssetSnapshot]
    
    @State private var draftContribution: Double = 0
    @State private var draftSpending: Double = 0
    @State private var draftWithdrawalRate: Double = 0.04
    
    var currentAssets: Double {
        RetirementCalculator.recommendedAssetsTotal(from: assets)
    }
    
    var draftTargetAmount: Double {
        let annual = draftSpending * 12
        return draftWithdrawalRate > 0 ? annual / draftWithdrawalRate : 0
    }
    
    var monthsToRetirement: Int? {
        RetirementCalculator.monthsToRetirement(
            currentAssets: currentAssets,
            monthlyContribution: draftContribution,
            targetAmount: draftTargetAmount
        )
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("当前方案")
                        .font(.headline)
                    StatRow(label: "当前可退休资金", value: currentAssets.asRMB())
                    StatRow(label: "目标退休资金", value: draftTargetAmount.asRMB())
                }
                .appCardStyle()
                
                simulationStepper(title: "每月退休储备", value: $draftContribution, step: 1000, format: .currency(code: "CNY"))
                simulationStepper(title: "退休后月支出", value: $draftSpending, step: 1000, format: .currency(code: "CNY"))
                simulationStepper(title: "退休提款比例", value: $draftWithdrawalRate, step: 0.005, format: .percent.precision(.fractionLength(1)))
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("模拟结果")
                        .font(.headline)
                    StatRow(label: "目标退休资金", value: draftTargetAmount.asRMB())
                    StatRow(label: "预计财务退休", value: monthsToRetirement.map { "\(($0 / 12) + Calendar.current.component(.year, from: .now))年" } ?? "暂时无法达到")
                }
                .appCardStyle()
            }
            .padding(20)
        }
        .background(AppTheme.background)
        .navigationTitle("情景模拟")
        .onAppear {
            draftContribution = planning.monthlyNewContribution
            draftSpending = planning.monthlyRetirementSpending
            draftWithdrawalRate = planning.withdrawalRate
        }
    }
    
    private func simulationStepper<F: FormatStyle>(title: String, value: Binding<Double>, step: Double, format: F) -> some View where F.FormatInput == Double, F.FormatOutput == String {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
            Stepper(value: value, in: 0...1_000_000, step: step) {
                Text(value.wrappedValue.formatted(format))
                    .font(.title3.bold())
                    .foregroundStyle(AppTheme.primary)
            }
        }
        .appCardStyle()
    }
}
