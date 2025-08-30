

//
//  SharedModels.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import Foundation
import SwiftUI
import SwiftData

// MARK: - Shared Type Aliases for Compatibility

// MARK: - Shared Temporary Models for Compilation

// Temporary PatientProfile for UI compilation
struct TempPatientProfile {
    var age: Int = 25
    var weightKg: Double? = nil
    var heightCm: Double? = nil
    var calculatedBMI: Double? = nil
    var hypertensionUncontrolled: Bool = false
    var migraineWithAura: Bool = false
    var smoker: Bool = false
    var vteHistory: Bool = false
    var diabetes: Bool = false
    var breastCancer: Bool = false
    var liverDisease: Bool = false
    var cardiovascularDisease: Bool = false
    
    func getActiveMedicalConditions() -> [String] {
        var conditions: [String] = []
        if hypertensionUncontrolled { conditions.append("hypertension_uncontrolled") }
        if migraineWithAura { conditions.append("migraine_with_aura") }
        if smoker { conditions.append("smoking") }
        if vteHistory { conditions.append("vte_disorders") }
        if diabetes { conditions.append("diabetes") }
        if breastCancer { conditions.append("breast_cancer") }
        if liverDisease { conditions.append("liver_disease") }
        if cardiovascularDisease { conditions.append("cardiovascular_disease") }
        return conditions
    }
}

// Temporary MECDecisionResult for UI compilation
struct TempMECDecisionResult: Identifiable {
    let id = UUID()
    let method: TempContraceptiveMethod
    let mec: TempMECCategory
    let reasons: [String]
    let citations: [String] // Simplified
    let contraindications: [String]
    let precautions: [String]
    let supportingConditions: [String]
}

// Temporary ContraceptiveMethod for UI compilation
enum TempContraceptiveMethod: String, CaseIterable {
    case cuIUD = "copper_iud"
    case coc_2ndGen = "coc_2nd_generation"
    case implant = "subdermal_implant"
    case pop = "progestin_only_pill"
    case dmpa = "depot_medroxyprogesterone"
    case lngIUD = "lng_iud"
    
    var displayName: String {
        switch self {
        case .cuIUD: return "DIU de cobre"
        case .coc_2ndGen: return "Anticonceptivos orales combinados (2ª gen)"
        case .implant: return "Implante subdérmico"
        case .pop: return "Píldora solo progestina"
        case .dmpa: return "Inyección de depósito (DMPA)"
        case .lngIUD: return "DIU liberador de levonorgestrel"
        }
    }
}

// Temporary MECCategory for UI compilation
enum TempMECCategory: Int {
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
    
    var color: Color {
        switch self {
        case .category1: return .green
        case .category2: return .yellow
        case .category3: return .orange
        case .category4: return .red
        }
    }
}
