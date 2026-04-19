import Foundation

enum RetirementCalculator {
    static func recommendedAssetsTotal(from assets: [AssetSnapshot]) -> Double {
        assets
            .filter { $0.isIncludedInRetirement }
            .reduce(0) { $0 + $1.amount }
    }
    
    static func cautiousAssetsTotal(from assets: [AssetSnapshot]) -> Double {
        assets
            .filter { $0.category.inclusion == .cautious }
            .reduce(0) { $0 + $1.amount }
    }
    
    static func annualSpending(from settings: PlanningSettings) -> Double {
        settings.monthlyRetirementSpending * 12
    }
    
    static func targetAmount(from settings: PlanningSettings) -> Double {
        guard settings.withdrawalRate > 0 else { return 0 }
        return annualSpending(from: settings) / settings.withdrawalRate
    }
    
    static func progress(assets: Double, target: Double) -> Double {
        guard target > 0 else { return 0 }
        return assets / target
    }
    
    static func monthsToRetirement(currentAssets: Double, monthlyContribution: Double, targetAmount: Double) -> Int? {
        if currentAssets >= targetAmount { return 0 }
        guard monthlyContribution > 0 else { return nil }
        
        var assets = currentAssets
        for month in 1...1200 {
            assets += monthlyContribution
            if assets >= targetAmount {
                return month
            }
        }
        return nil
    }
    
    static func financialRetirementYear(currentYear: Int, monthsToRetirement: Int?) -> Int? {
        guard let monthsToRetirement else { return nil }
        return currentYear + monthsToRetirement / 12
    }
    
    static func financialRetirementAge(currentAge: Int, monthsToRetirement: Int?) -> Double? {
        guard let monthsToRetirement else { return nil }
        return Double(currentAge) + (Double(monthsToRetirement) / 12.0)
    }
}
