//
//  ComprehensivePatientModel.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import Foundation
import SwiftData

// MARK: - Comprehensive Patient Profile
struct ComprehensivePatientProfile: Identifiable, Codable {
    let id = UUID()
    var createdAt = Date()
    var lastUpdated = Date()
    
    // MARK: - Basic Information
    var firstName: String = ""
    var lastName: String = ""
    var dateOfBirth: Date = Date()
    var identificationNumber: String = ""
    var phoneNumber: String = ""
    var email: String = ""
    var address: String = ""
    var occupation: String = ""
    var maritalStatus: MaritalStatus = .single
    
    // MARK: - Physical Measurements
    var age: Int {
        Calendar.current.dateComponents([.year], from: dateOfBirth, to: Date()).year ?? 0
    }
    var weightKg: Double?
    var heightCm: Double?
    var calculatedBMI: Double? {
        guard let weight = weightKg, let height = heightCm, height > 0 else { return nil }
        return weight / pow(height / 100, 2)
    }
    
    // MARK: - Gynecological History
    var lastMenstrualPeriod: Date?
    var menstrualRegularity: MenstrualRegularity = .regular
    var cycleLength: Int = 28
    var menstrualFlow: MenstrualFlow = .normal
    var dysmenorrhea: Bool = false
    var menorrhagia: Bool = false
    
    // MARK: - Obstetric History
    var pregnancies: Int = 0
    var fullTermDeliveries: Int = 0
    var pretermDeliveries: Int = 0
    var miscarriages: Int = 0
    var abortions: Int = 0
    var ectopicPregnancies: Int = 0
    var lastDeliveryDate: Date?
    var cesareanSections: Int = 0
    
    // MARK: - Contraceptive History
    var previousContraceptives: [PreviousContraceptive] = []
    var currentContraceptive: String = ""
    var contraceptiveDuration: String = ""
    var sideEffects: [String] = []
    var reasonForChange: String = ""
    
    // MARK: - Medical Conditions
    var hypertensionUncontrolled: Bool = false
    var migraineWithAura: Bool = false
    var smoker: Bool = false
    var vteHistory: Bool = false
    var diabetes: Bool = false
    var breastCancer: Bool = false
    var liverDisease: Bool = false
    var cardiovascularDisease: Bool = false
    var thyroidDisease: Bool = false
    var epilepsy: Bool = false
    var depression: Bool = false
    var obesity: Bool = false
    var polycysticOvarySyndrome: Bool = false
    var endometriosis: Bool = false
    var fibroids: Bool = false
    
    // MARK: - Family History
    var familyHistory: FamilyHistory = FamilyHistory()
    
    // MARK: - Current Medications
    var currentMedications: [Medication] = []
    var allergies: [String] = []
    
    // MARK: - Surgical History
    var surgicalHistory: [Surgery] = []
    
    // MARK: - Social History
    var alcoholConsumption: AlcoholConsumption = .none
    var drugUse: Bool = false
    var exerciseFrequency: ExerciseFrequency = .moderate
    var stressLevel: StressLevel = .moderate
    
    // MARK: - Preferences
    var contraceptivePreferences: [ContraceptivePreference] = []
    var futurePregnancyPlans: FuturePregnancyPlans = .undecided
    var partnerInvolvement: Bool = true
    
    // MARK: - Helper Methods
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
        if thyroidDisease { conditions.append("thyroid_disease") }
        if epilepsy { conditions.append("epilepsy") }
        if depression { conditions.append("depression") }
        if obesity { conditions.append("obesity") }
        if polycysticOvarySyndrome { conditions.append("pcos") }
        if endometriosis { conditions.append("endometriosis") }
        if fibroids { conditions.append("fibroids") }
        return conditions
    }
    
    func getMedicationInteractions() -> [MedicationInteraction] {
        var interactions: [MedicationInteraction] = []
        
        for medication in currentMedications {
            for contraceptive in TempContraceptiveMethod.allCases {
                let interaction = MedicationInteractionEvaluator.evaluateInteraction(
                    medication: medication,
                    contraceptive: contraceptive,
                    patientProfile: self
                )
                if interaction.severity != .none {
                    interactions.append(interaction)
                }
            }
        }
        
        return interactions
    }
    
    func getPregnancyRisk() -> PregnancyRisk {
        return PregnancyRiskEvaluator.evaluateRisk(profile: self)
    }
}

// MARK: - Supporting Enums and Structs

enum MaritalStatus: String, CaseIterable, Codable {
    case single = "single"
    case married = "married"
    case divorced = "divorced"
    case widowed = "widowed"
    case cohabiting = "cohabiting"
    
    var displayName: String {
        switch self {
        case .single: return "Soltera"
        case .married: return "Casada"
        case .divorced: return "Divorciada"
        case .widowed: return "Viuda"
        case .cohabiting: return "Conviviendo"
        }
    }
}

enum MenstrualRegularity: String, CaseIterable, Codable {
    case regular = "regular"
    case irregular = "irregular"
    case amenorrhea = "amenorrhea"
    case oligomenorrhea = "oligomenorrhea"
    
    var displayName: String {
        switch self {
        case .regular: return "Regular"
        case .irregular: return "Irregular"
        case .amenorrhea: return "Amenorrea"
        case .oligomenorrhea: return "Oligomenorrea"
        }
    }
}

enum MenstrualFlow: String, CaseIterable, Codable {
    case light = "light"
    case normal = "normal"
    case heavy = "heavy"
    case veryHeavy = "very_heavy"
    
    var displayName: String {
        switch self {
        case .light: return "Leve"
        case .normal: return "Normal"
        case .heavy: return "Abundante"
        case .veryHeavy: return "Muy abundante"
        }
    }
}

struct PreviousContraceptive: Codable, Identifiable {
    let id = UUID()
    var name: String
    var startDate: Date
    var endDate: Date?
    var reasonForDiscontinuation: String
    var sideEffects: [String]
    var effectiveness: ContraceptiveEffectiveness
}

enum ContraceptiveEffectiveness: String, CaseIterable, Codable {
    case excellent = "excellent"
    case good = "good"
    case fair = "fair"
    case poor = "poor"
    
    var displayName: String {
        switch self {
        case .excellent: return "Excelente"
        case .good: return "Buena"
        case .fair: return "Regular"
        case .poor: return "Mala"
        }
    }
}

struct FamilyHistory: Codable {
    var breastCancer: Bool = false
    var ovarianCancer: Bool = false
    var cardiovascularDisease: Bool = false
    var diabetes: Bool = false
    var hypertension: Bool = false
    var thrombosis: Bool = false
    var migraine: Bool = false
    var depression: Bool = false
    var thyroidDisease: Bool = false
}

struct Medication: Codable, Identifiable {
    let id = UUID()
    var name: String
    var dosage: String
    var frequency: String
    var startDate: Date
    var endDate: Date?
    var prescribedBy: String
    var reason: String
    var category: MedicationCategory
    var interactions: [String] = []
}

enum MedicationCategory: String, CaseIterable, Codable {
    case antibiotics = "antibiotics"
    case antidepressants = "antidepressants"
    case antiepileptics = "antiepileptics"
    case antihypertensives = "antihypertensives"
    case antidiabetics = "antidiabetics"
    case thyroid = "thyroid"
    case painkillers = "painkillers"
    case supplements = "supplements"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .antibiotics: return "Antibióticos"
        case .antidepressants: return "Antidepresivos"
        case .antiepileptics: return "Antiepilépticos"
        case .antihypertensives: return "Antihipertensivos"
        case .antidiabetics: return "Antidiabéticos"
        case .thyroid: return "Tiroides"
        case .painkillers: return "Analgésicos"
        case .supplements: return "Suplementos"
        case .other: return "Otros"
        }
    }
}

struct Surgery: Codable, Identifiable {
    let id = UUID()
    var name: String
    var date: Date
    var hospital: String
    var surgeon: String
    var complications: String?
    var recoveryTime: String?
}

enum AlcoholConsumption: String, CaseIterable, Codable {
    case none = "none"
    case occasional = "occasional"
    case moderate = "moderate"
    case heavy = "heavy"
    
    var displayName: String {
        switch self {
        case .none: return "Ninguno"
        case .occasional: return "Ocasional"
        case .moderate: return "Moderado"
        case .heavy: return "Excesivo"
        }
    }
}

enum ExerciseFrequency: String, CaseIterable, Codable {
    case sedentary = "sedentary"
    case light = "light"
    case moderate = "moderate"
    case active = "active"
    case veryActive = "very_active"
    
    var displayName: String {
        switch self {
        case .sedentary: return "Sedentaria"
        case .light: return "Ligero"
        case .moderate: return "Moderado"
        case .active: return "Activo"
        case .veryActive: return "Muy activo"
        }
    }
}

enum StressLevel: String, CaseIterable, Codable {
    case low = "low"
    case moderate = "moderate"
    case high = "high"
    case veryHigh = "very_high"
    
    var displayName: String {
        switch self {
        case .low: return "Bajo"
        case .moderate: return "Moderado"
        case .high: return "Alto"
        case .veryHigh: return "Muy alto"
        }
    }
}

enum ContraceptivePreference: String, CaseIterable, Codable {
    case hormonal = "hormonal"
    case nonHormonal = "non_hormonal"
    case longActing = "long_acting"
    case shortActing = "short_acting"
    case reversible = "reversible"
    case permanent = "permanent"
    case natural = "natural"
    
    var displayName: String {
        switch self {
        case .hormonal: return "Hormonal"
        case .nonHormonal: return "No hormonal"
        case .longActing: return "Largo plazo"
        case .shortActing: return "Corto plazo"
        case .reversible: return "Reversible"
        case .permanent: return "Permanente"
        case .natural: return "Natural"
        }
    }
}

enum FuturePregnancyPlans: String, CaseIterable, Codable {
    case planning = "planning"
    case notPlanning = "not_planning"
    case undecided = "undecided"
    case completed = "completed"
    
    var displayName: String {
        switch self {
        case .planning: return "Planificando"
        case .notPlanning: return "No planificando"
        case .undecided: return "Indecisa"
        case .completed: return "Completada"
        }
    }
}

// MARK: - Medication Interaction Models
struct MedicationInteraction: Identifiable {
    let id = UUID()
    let medication: Medication
    let contraceptive: TempContraceptiveMethod
    let severity: InteractionSeverity
    let description: String
    let recommendation: String
    let evidence: String
}

enum InteractionSeverity: String, CaseIterable {
    case none = "none"
    case minor = "minor"
    case moderate = "moderate"
    case major = "major"
    case contraindicated = "contraindicated"
    
    var displayName: String {
        switch self {
        case .none: return "Sin interacción"
        case .minor: return "Menor"
        case .moderate: return "Moderada"
        case .major: return "Mayor"
        case .contraindicated: return "Contraindicado"
        }
    }
    
    var color: String {
        switch self {
        case .none: return "green"
        case .minor: return "yellow"
        case .moderate: return "orange"
        case .major: return "red"
        case .contraindicated: return "red"
        }
    }
}

// MARK: - Pregnancy Risk Models
struct PregnancyRisk: Identifiable {
    let id = UUID()
    let level: RiskLevel
    let factors: [String]
    let recommendations: [String]
    let monitoring: [String]
}

enum RiskLevel: String, CaseIterable {
    case low = "low"
    case moderate = "moderate"
    case high = "high"
    case veryHigh = "very_high"
    
    var displayName: String {
        switch self {
        case .low: return "Bajo"
        case .moderate: return "Moderado"
        case .high: return "Alto"
        case .veryHigh: return "Muy alto"
        }
    }
    
    var color: String {
        switch self {
        case .low: return "green"
        case .moderate: return "yellow"
        case .high: return "orange"
        case .veryHigh: return "red"
        }
    }
}
