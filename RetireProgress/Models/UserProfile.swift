import Foundation
import SwiftData

enum Gender: String, Codable, CaseIterable, Identifiable {
    case male
    case female
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .male: "男"
        case .female: "女"
        }
    }
    
    var statutoryRetirementAge: Int {
        switch self {
        case .male: 60
        case .female: 55
        }
    }
}

@Model
final class UserProfile {
    var age: Int
    var genderRawValue: String
    var createdAt: Date
    
    init(age: Int, gender: Gender, createdAt: Date = .now) {
        self.age = age
        self.genderRawValue = gender.rawValue
        self.createdAt = createdAt
    }
    
    var gender: Gender {
        get { Gender(rawValue: genderRawValue) ?? .male }
        set { genderRawValue = newValue.rawValue }
    }
    
    var statutoryRetirementAge: Int {
        gender.statutoryRetirementAge
    }
}
