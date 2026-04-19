import Foundation
import SwiftData

enum AssetCategory: String, Codable, CaseIterable, Identifiable {
    case checking
    case timeDeposit
    case moneyMarket
    case stocks
    case etf
    case publicFunds
    case bonds
    case brokerCash
    case pension
    case policyCashValue
    case restricted
    case realEstate
    case insurance
    case privateEquity
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .checking: "银行活期储蓄"
        case .timeDeposit: "银行定期存款"
        case .moneyMarket: "货币基金"
        case .stocks: "股票账户"
        case .etf: "ETF"
        case .publicFunds: "公募基金"
        case .bonds: "债券或债券基金"
        case .brokerCash: "券商账户现金"
        case .pension: "养老金账户"
        case .policyCashValue: "保单现金价值"
        case .restricted: "其他受限账户"
        case .realEstate: "房产"
        case .insurance: "长期保险"
        case .privateEquity: "未上市股权或私募资产"
        }
    }

    var definition: String {
        switch self {
        case .checking:
            "银行活期储蓄是你在活期账户中可随时支取的余额，比如工资卡和借记卡里的可用金额。"
        case .timeDeposit:
            "银行定期存款是有约定存期的存款类资产，通常可提前支取，但可能有一定利息损失。"
        case .moneyMarket:
            "货币基金通常流动性较高、波动较小，常见于零钱理财类产品。"
        case .stocks:
            "股票账户金额是你持有上市股票的当前市值，价格会随市场波动。"
        case .etf:
            "ETF 是可在交易所买卖的基金产品，通常流动性较好。"
        case .publicFunds:
            "公募基金是可申购赎回的基金资产，到账时间会因基金类型不同而变化。"
        case .bonds:
            "债券或债券基金属于偏稳健类资产，通常波动低于股票类。"
        case .brokerCash:
            "券商账户现金是证券账户中尚未投资、可以继续买入或转出的现金。"
        case .pension:
            "养老金账户可能有提取年龄或制度限制，是否计入可由你自行决定。"
        case .policyCashValue:
            "保单现金价值是保险合同可退保得到的现金部分，实际可用金额可能受规则影响。"
        case .restricted:
            "其他受限账户指提取条件较多或变现周期较长的账户资金。"
        case .realEstate:
            "房产价值通常较高，但变现周期和交易成本也较高。"
        case .insurance:
            "长期保险通常以保障为主，提前退出可能有损失。"
        case .privateEquity:
            "未上市股权或私募资产通常流动性较低，变现周期不确定。"
        }
    }
    
    var inclusion: AssetInclusion {
        switch self {
        case .checking, .timeDeposit, .moneyMarket, .stocks, .etf, .publicFunds, .bonds, .brokerCash:
            .recommended
        case .pension, .policyCashValue, .restricted:
            .cautious
        case .realEstate, .insurance, .privateEquity:
            .excluded
        }
    }
}

enum AssetInclusion: String, Codable {
    case recommended
    case cautious
    case excluded
}

@Model
final class AssetSnapshot {
    var categoryRawValue: String
    var amount: Double
    var includeInRetirementOverride: Bool?
    var updatedAt: Date

    init(
        category: AssetCategory,
        amount: Double = 0,
        includeInRetirementOverride: Bool? = nil,
        updatedAt: Date = .now
    ) {
        self.categoryRawValue = category.rawValue
        self.amount = amount
        self.includeInRetirementOverride = includeInRetirementOverride
        self.updatedAt = updatedAt
    }
    
    var category: AssetCategory {
        get { AssetCategory(rawValue: categoryRawValue) ?? .checking }
        set { categoryRawValue = newValue.rawValue }
    }

    var isIncludedInRetirement: Bool {
        get { includeInRetirementOverride ?? (category.inclusion == .recommended) }
        set { includeInRetirementOverride = newValue }
    }
}
