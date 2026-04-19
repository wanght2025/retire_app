import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var allProfiles: [UserProfile]
    @Query private var allSettings: [PlanningSettings]
    @Query private var allAssets: [AssetSnapshot]
    @Bindable var profile: UserProfile
    @Bindable var planning: PlanningSettings
    @State private var showingResetQuestionnaire = false
    @State private var showingWithdrawalInfo = false
    
    var body: some View {
        Form {
            Section("当前设置") {
                Stepper("退休后月支出  \(planning.monthlyRetirementSpending.asRMB())", value: $planning.monthlyRetirementSpending, in: 0...500_000, step: 1000)
                Stepper("每月退休储备  \(planning.monthlyNewContribution.asRMB())", value: $planning.monthlyNewContribution, in: 0...500_000, step: 1000)
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 6) {
                        Text("退休年支取比例")
                        Button {
                            showingWithdrawalInfo = true
                        } label: {
                            Image(systemName: "exclamationmark.circle")
                                .foregroundStyle(AppTheme.accent)
                        }
                        .buttonStyle(.plain)
                    }
                    Stepper(
                        planning.withdrawalRate.asPercent(maximumFractionDigits: 1),
                        value: $planning.withdrawalRate,
                        in: 0.02...0.08,
                        step: 0.005
                    )
                }
            }
            
            Section("法定退休对照") {
                Picker("性别", selection: $profile.genderRawValue) {
                    Text("男").tag(Gender.male.rawValue)
                    Text("女").tag(Gender.female.rawValue)
                }
                Text("法定退休年龄：\(profile.statutoryRetirementAge)岁")
                    .foregroundStyle(AppTheme.mutedText)
            }

            Section("重新回答首次问题") {
                Button("重新走首次问答流程", role: .destructive) {
                    showingResetQuestionnaire = true
                }
                Text("会清空当前录入数据，并回到首个问题页。")
                    .font(.footnote)
                    .foregroundStyle(AppTheme.mutedText)
            }
        }
        .navigationTitle("设置")
        .alert("确认重新回答？", isPresented: $showingResetQuestionnaire) {
            Button("取消", role: .cancel) {}
            Button("确认清空并重来", role: .destructive) {
                resetAllData()
            }
        } message: {
            Text("这会删除当前资产和参数记录。")
        }
        .alert("退休年支取比例", isPresented: $showingWithdrawalInfo) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text("指退休后每年从退休资金中取出多少比例作为生活费")
        }
        .onDisappear {
            try? modelContext.save()
        }
    }

    private func resetAllData() {
        for item in allAssets { modelContext.delete(item) }
        for item in allSettings { modelContext.delete(item) }
        for item in allProfiles { modelContext.delete(item) }
        try? modelContext.save()
    }
}
