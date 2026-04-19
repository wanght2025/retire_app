import SwiftUI
import SwiftData

struct AssetsView: View {
    @Environment(\.modelContext) private var modelContext
    let assets: [AssetSnapshot]
    
    var body: some View {
        List {
            Section("推荐计入") {
                assetRows(for: .recommended)
            }
            Section("谨慎计入") {
                assetRows(for: .cautious)
            }
            Section("默认不计入") {
                assetRows(for: .excluded)
            }
        }
        .scrollContentBackground(.hidden)
        .background(AppTheme.background)
        .navigationTitle("资金录入")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            seedMissingAssetsIfNeeded()
        }
    }
    
    @ViewBuilder
    private func assetRows(for inclusion: AssetInclusion) -> some View {
        ForEach(AssetCategory.allCases.filter { $0.inclusion == inclusion }) { category in
            if let existing = asset(for: category) {
                AssetAmountRow(asset: existing)
            }
        }
    }
    
    private func asset(for category: AssetCategory) -> AssetSnapshot? {
        assets.first(where: { $0.category == category })
    }
    
    private func seedMissingAssetsIfNeeded() {
        for category in AssetCategory.allCases {
            if asset(for: category) == nil {
                modelContext.insert(AssetSnapshot(category: category))
            }
        }
    }
}

private struct AssetAmountRow: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var asset: AssetSnapshot
    @State private var showingDefinition = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text(asset.category.title)
                    .font(.body.weight(.medium))
                Button {
                    showingDefinition = true
                } label: {
                    Image(systemName: "exclamationmark.circle")
                        .foregroundStyle(AppTheme.accent)
                }
                .buttonStyle(.plain)
                Spacer()
                inclusionBadge
            }

            if asset.category.inclusion != .recommended {
                Picker("计入规则", selection: inclusionBinding) {
                    Text("计入").tag(true)
                    Text("不计入").tag(false)
                }
                .pickerStyle(.segmented)
            }

            HStack {
                Text("金额")
                    .foregroundStyle(AppTheme.mutedText)
                Spacer()
                TextField("0", value: $asset.amount, format: .number)
                    .multilineTextAlignment(.trailing)
                    .keyboardType(.decimalPad)
                    .frame(width: 140)
            }
        }
        .listRowBackground(Color.white)
        .onChange(of: asset.amount) {
            persist()
        }
        .onChange(of: asset.includeInRetirementOverride) {
            persist()
        }
        .alert("资金项说明", isPresented: $showingDefinition) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text(asset.category.definition)
        }
    }

    private var inclusionBinding: Binding<Bool> {
        Binding {
            asset.isIncludedInRetirement
        } set: { newValue in
            asset.isIncludedInRetirement = newValue
        }
    }

    private var inclusionBadge: some View {
        Text(asset.isIncludedInRetirement ? "计入" : "不计入")
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(asset.isIncludedInRetirement ? AppTheme.primarySoft : AppTheme.background)
            .foregroundStyle(asset.isIncludedInRetirement ? AppTheme.primary : AppTheme.mutedText)
            .clipShape(Capsule())
    }

    private func persist() {
        asset.updatedAt = .now
        try? modelContext.save()
    }
}
