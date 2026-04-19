import Foundation
import SwiftData

@Model
final class PlanningSettings {
    var monthlyRetirementSpending: Double
    var monthlyNewContribution: Double
    var withdrawalRate: Double
    var updatedAt: Date
    
    init(
        monthlyRetirementSpending: Double,
        monthlyNewContribution: Double = 0,
        withdrawalRate: Double = 0.04,
        updatedAt: Date = .now
    ) {
        self.monthlyRetirementSpending = monthlyRetirementSpending
        self.monthlyNewContribution = monthlyNewContribution
        self.withdrawalRate = withdrawalRate
        self.updatedAt = updatedAt
    }
}
