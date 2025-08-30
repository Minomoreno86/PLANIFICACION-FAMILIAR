//
//  SimplePatientModel.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import Foundation
import SwiftData

// MARK: - Type Aliases for Compatibility
typealias PatientProfile = SimplePatientProfile

// MARK: - Simple Patient Profile
@Model
final class SimplePatientProfile {
    @Attribute(.unique) var id: UUID
    var age: Int
    var weightKg: Double?
    var heightCm: Double?
    
    // Basic Risk Factors
    var hypertensionUncontrolled: Bool = false
    var migraineWithAura: Bool = false
    var vteHistory: Bool = false
    var smoker: Bool = false
    var breastCancerCurrent: Bool = false
    
    var createdAt: Date
    var updatedAt: Date
    
    init(age: Int) {
        self.id = UUID()
        self.age = age
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    var calculatedBMI: Double? {
        guard let weight = weightKg, let height = heightCm, height > 0 else { return nil }
        let heightInMeters = height / 100.0
        return weight / (heightInMeters * heightInMeters)
    }
    
    func getActiveRiskFactors() -> [String] {
        var risks: [String] = []
        
        if hypertensionUncontrolled { risks.append("Hipertensión no controlada") }
        if migraineWithAura { risks.append("Migraña con aura") }
        if vteHistory { risks.append("Historia de trombosis") }
        if smoker { risks.append("Fumadora") }
        if breastCancerCurrent { risks.append("Cáncer de mama actual") }
        
        return risks
    }
    
    var isHighRisk: Bool {
        return hypertensionUncontrolled || migraineWithAura || vteHistory || breastCancerCurrent
    }
}

// MARK: - Simple MEC Categories
enum SimpleMECCategory: Int, CaseIterable {
    case category1 = 1
    case category2 = 2
    case category3 = 3
    case category4 = 4
    
    var displayName: String {
        switch self {
        case .category1: return "MEC 1 - Sin restricciones"
        case .category2: return "MEC 2 - Ventajas superan riesgos"
        case .category3: return "MEC 3 - Riesgos superan ventajas"
        case .category4: return "MEC 4 - Riesgo inaceptable"
        }
    }
    
    var color: String {
        switch self {
        case .category1: return "green"
        case .category2: return "blue"
        case .category3: return "orange"
        case .category4: return "red"
        }
    }
}

// MARK: - Simple Contraceptive Method
enum SimpleContraceptiveMethod: String, CaseIterable {
    case combinedPill = "combined_pill"
    case progestinPill = "progestin_pill"
    case copperIUD = "copper_iud"
    case hormonalIUD = "hormonal_iud"
    case implant = "implant"
    case injection = "injection"
    case condom = "condom"
    
    var displayName: String {
        switch self {
        case .combinedPill: return "Píldora combinada"
        case .progestinPill: return "Píldora de progestina"
        case .copperIUD: return "DIU de cobre"
        case .hormonalIUD: return "DIU hormonal"
        case .implant: return "Implante"
        case .injection: return "Inyección"
        case .condom: return "Condón"
        }
    }
    
    var hasEstrogen: Bool {
        return self == .combinedPill
    }
}

// MARK: - Simple Evaluation Result
struct SimpleEvaluationResult {
    let method: SimpleContraceptiveMethod
    let category: SimpleMECCategory
    let reason: String
    let isRecommended: Bool
    
    init(method: SimpleContraceptiveMethod, category: SimpleMECCategory, reason: String) {
        self.method = method
        self.category = category
        self.reason = reason
        self.isRecommended = category == .category1 || category == .category2
    }
}

// MARK: - Simple MEC Evaluator
class SimpleMECEvaluator {
    static func evaluate(profile: SimplePatientProfile) -> [SimpleEvaluationResult] {
        var results: [SimpleEvaluationResult] = []
        
        for method in SimpleContraceptiveMethod.allCases {
            let result = evaluateMethod(method, for: profile)
            results.append(result)
        }
        
        return results.sorted { $0.category.rawValue < $1.category.rawValue }
    }
    
    private static func evaluateMethod(_ method: SimpleContraceptiveMethod, for profile: SimplePatientProfile) -> SimpleEvaluationResult {
        
        // Check for absolute contraindications (MEC 4)
        if method.hasEstrogen {
            if profile.hypertensionUncontrolled {
                return SimpleEvaluationResult(method: method, category: .category4, reason: "Hipertensión no controlada")
            }
            if profile.migraineWithAura {
                return SimpleEvaluationResult(method: method, category: .category4, reason: "Migraña con aura")
            }
            if profile.vteHistory {
                return SimpleEvaluationResult(method: method, category: .category4, reason: "Historia de trombosis")
            }
            if profile.age >= 35 && profile.smoker {
                return SimpleEvaluationResult(method: method, category: .category4, reason: "Edad ≥35 años + fumadora")
            }
        }
        
        if profile.breastCancerCurrent && method != .copperIUD && method != .condom {
            return SimpleEvaluationResult(method: method, category: .category4, reason: "Cáncer de mama actual")
        }
        
        // Check for cautions (MEC 3)
        if method.hasEstrogen && profile.smoker && profile.age < 35 {
            return SimpleEvaluationResult(method: method, category: .category3, reason: "Fumadora")
        }
        
        // Default to safe (MEC 1)
        return SimpleEvaluationResult(method: method, category: .category1, reason: "Sin restricciones identificadas")
    }
}