//
//  PregnancyRiskEvaluator.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import Foundation

// MARK: - Pregnancy Risk Evaluator
class PregnancyRiskEvaluator {
    
    static func evaluateRisk(profile: ComprehensivePatientProfile) -> PregnancyRisk {
        
        var riskFactors: [String] = []
        var recommendations: [String] = []
        var monitoring: [String] = []
        var riskLevel: RiskLevel = .low
        
        // MARK: - Age-based Risk Assessment
        let ageRisk = evaluateAgeRisk(age: profile.age)
        if ageRisk.level.rawValue > riskLevel.rawValue {
            riskLevel = ageRisk.level
        }
        riskFactors.append(contentsOf: ageRisk.factors)
        recommendations.append(contentsOf: ageRisk.recommendations)
        monitoring.append(contentsOf: ageRisk.monitoring)
        
        // MARK: - Medical Conditions Risk
        let medicalRisk = evaluateMedicalConditionsRisk(profile: profile)
        if medicalRisk.level.rawValue > riskLevel.rawValue {
            riskLevel = medicalRisk.level
        }
        riskFactors.append(contentsOf: medicalRisk.factors)
        recommendations.append(contentsOf: medicalRisk.recommendations)
        monitoring.append(contentsOf: medicalRisk.monitoring)
        
        // MARK: - Obstetric History Risk
        let obstetricRisk = evaluateObstetricHistoryRisk(profile: profile)
        if obstetricRisk.level.rawValue > riskLevel.rawValue {
            riskLevel = obstetricRisk.level
        }
        riskFactors.append(contentsOf: obstetricRisk.factors)
        recommendations.append(contentsOf: obstetricRisk.recommendations)
        monitoring.append(contentsOf: obstetricRisk.monitoring)
        
        // MARK: - Social Factors Risk
        let socialRisk = evaluateSocialFactorsRisk(profile: profile)
        if socialRisk.level.rawValue > riskLevel.rawValue {
            riskLevel = socialRisk.level
        }
        riskFactors.append(contentsOf: socialRisk.factors)
        recommendations.append(contentsOf: socialRisk.recommendations)
        monitoring.append(contentsOf: socialRisk.monitoring)
        
        // MARK: - Medication Interactions Risk
        let medicationRisk = evaluateMedicationRisk(profile: profile)
        if medicationRisk.level.rawValue > riskLevel.rawValue {
            riskLevel = medicationRisk.level
        }
        riskFactors.append(contentsOf: medicationRisk.factors)
        recommendations.append(contentsOf: medicationRisk.recommendations)
        monitoring.append(contentsOf: medicationRisk.monitoring)
        
        return PregnancyRisk(
            level: riskLevel,
            factors: riskFactors,
            recommendations: recommendations,
            monitoring: monitoring
        )
    }
    
    // MARK: - Age Risk Evaluation
    private static func evaluateAgeRisk(age: Int) -> PregnancyRisk {
        var factors: [String] = []
        var recommendations: [String] = []
        var monitoring: [String] = []
        var level: RiskLevel = .low
        
        if age < 18 {
            level = .high
            factors.append("Edad menor de 18 años")
            factors.append("Riesgo de embarazo adolescente")
            recommendations.append("Educación integral en salud sexual")
            recommendations.append("Considerar métodos de larga duración")
            monitoring.append("Seguimiento psicosocial")
            monitoring.append("Monitoreo de cumplimiento")
        } else if age >= 35 {
            level = .moderate
            factors.append("Edad avanzada (≥35 años)")
            factors.append("Mayor riesgo de complicaciones obstétricas")
            recommendations.append("Evaluación preconcepcional")
            recommendations.append("Screening genético si es necesario")
            monitoring.append("Monitoreo de presión arterial")
            monitoring.append("Control glucémico si aplica")
        } else if age >= 40 {
            level = .high
            factors.append("Edad muy avanzada (≥40 años)")
            factors.append("Alto riesgo de complicaciones")
            recommendations.append("Evaluación médica completa")
            recommendations.append("Considerar métodos permanentes")
            monitoring.append("Monitoreo cardiovascular")
            monitoring.append("Seguimiento endocrinológico")
        }
        
        return PregnancyRisk(level: level, factors: factors, recommendations: recommendations, monitoring: monitoring)
    }
    
    // MARK: - Medical Conditions Risk
    private static func evaluateMedicalConditionsRisk(profile: ComprehensivePatientProfile) -> PregnancyRisk {
        var factors: [String] = []
        var recommendations: [String] = []
        var monitoring: [String] = []
        var level: RiskLevel = .low
        
        // High-risk conditions
        if profile.hypertensionUncontrolled {
            level = .high
            factors.append("Hipertensión no controlada")
            recommendations.append("Control estricto de presión arterial")
            recommendations.append("Evitar anticonceptivos hormonales")
            monitoring.append("Monitoreo de presión arterial diario")
            monitoring.append("Evaluación cardiológica")
        }
        
        if profile.diabetes {
            level = .high
            factors.append("Diabetes mellitus")
            recommendations.append("Control glucémico estricto")
            recommendations.append("Evaluación oftalmológica")
            monitoring.append("Monitoreo de glucosa")
            monitoring.append("Control de hemoglobina glicosilada")
        }
        
        if profile.cardiovascularDisease {
            level = .veryHigh
            factors.append("Enfermedad cardiovascular")
            recommendations.append("Evaluación cardiológica completa")
            recommendations.append("Evitar anticonceptivos hormonales")
            monitoring.append("Monitoreo cardíaco")
            monitoring.append("Seguimiento cardiológico")
        }
        
        if profile.breastCancer {
            level = .high
            factors.append("Historia de cáncer de mama")
            recommendations.append("Evitar anticonceptivos hormonales")
            recommendations.append("Seguimiento oncológico")
            monitoring.append("Mamografía regular")
            monitoring.append("Evaluación ginecológica")
        }
        
        // Moderate-risk conditions
        if profile.migraineWithAura {
            if level.rawValue < RiskLevel.moderate.rawValue {
                level = .moderate
            }
            factors.append("Migraña con aura")
            recommendations.append("Evitar anticonceptivos combinados")
            recommendations.append("Considerar métodos solo progestina")
            monitoring.append("Monitoreo de síntomas neurológicos")
        }
        
        if profile.vteHistory {
            level = .high
            factors.append("Historia de trombosis venosa")
            recommendations.append("Evitar anticonceptivos hormonales")
            recommendations.append("Evaluación hematológica")
            monitoring.append("Monitoreo de coagulación")
            monitoring.append("Seguimiento hematológico")
        }
        
        if profile.liverDisease {
            level = .high
            factors.append("Enfermedad hepática")
            recommendations.append("Evitar anticonceptivos hormonales")
            recommendations.append("Evaluación hepática")
            monitoring.append("Pruebas de función hepática")
            monitoring.append("Seguimiento hepatológico")
        }
        
        if profile.obesity {
            if level.rawValue < RiskLevel.moderate.rawValue {
                level = .moderate
            }
            factors.append("Obesidad")
            recommendations.append("Control de peso")
            recommendations.append("Considerar métodos no hormonales")
            monitoring.append("Monitoreo de peso")
            monitoring.append("Control metabólico")
        }
        
        return PregnancyRisk(level: level, factors: factors, recommendations: recommendations, monitoring: monitoring)
    }
    
    // MARK: - Obstetric History Risk
    private static func evaluateObstetricHistoryRisk(profile: ComprehensivePatientProfile) -> PregnancyRisk {
        var factors: [String] = []
        var recommendations: [String] = []
        var monitoring: [String] = []
        var level: RiskLevel = .low
        
        if profile.ectopicPregnancies > 0 {
            level = .high
            factors.append("Historia de embarazo ectópico")
            recommendations.append("Evaluación de trompas")
            recommendations.append("Considerar métodos no hormonales")
            monitoring.append("Monitoreo de dolor pélvico")
            monitoring.append("Seguimiento ginecológico")
        }
        
        if profile.miscarriages >= 3 {
            level = .moderate
            factors.append("Historia de múltiples abortos")
            recommendations.append("Evaluación de causas")
            recommendations.append("Screening genético")
            monitoring.append("Monitoreo de embarazo temprano")
            monitoring.append("Seguimiento especializado")
        }
        
        if profile.cesareanSections >= 2 {
            level = .moderate
            factors.append("Múltiples cesáreas")
            recommendations.append("Evaluación de cicatriz uterina")
            recommendations.append("Considerar intervalo intergenésico")
            monitoring.append("Monitoreo de embarazo")
            monitoring.append("Evaluación obstétrica")
        }
        
        if profile.pretermDeliveries > 0 {
            level = .moderate
            factors.append("Historia de parto pretérmino")
            recommendations.append("Evaluación de causas")
            recommendations.append("Prevención de parto pretérmino")
            monitoring.append("Monitoreo de embarazo")
            monitoring.append("Seguimiento obstétrico")
        }
        
        return PregnancyRisk(level: level, factors: factors, recommendations: recommendations, monitoring: monitoring)
    }
    
    // MARK: - Social Factors Risk
    private static func evaluateSocialFactorsRisk(profile: ComprehensivePatientProfile) -> PregnancyRisk {
        var factors: [String] = []
        var recommendations: [String] = []
        var monitoring: [String] = []
        var level: RiskLevel = .low
        
        if profile.smoker {
            level = .moderate
            factors.append("Tabaquismo")
            recommendations.append("Cese del tabaquismo")
            recommendations.append("Evitar anticonceptivos combinados")
            monitoring.append("Monitoreo de función pulmonar")
            monitoring.append("Seguimiento de cese tabáquico")
        }
        
        if profile.alcoholConsumption == .heavy {
            level = .high
            factors.append("Consumo excesivo de alcohol")
            recommendations.append("Reducción del consumo de alcohol")
            recommendations.append("Evaluación psiquiátrica")
            monitoring.append("Monitoreo de función hepática")
            monitoring.append("Seguimiento psiquiátrico")
        }
        
        if profile.drugUse {
            level = .high
            factors.append("Uso de drogas")
            recommendations.append("Tratamiento de adicciones")
            recommendations.append("Evaluación psiquiátrica")
            monitoring.append("Monitoreo de toxicología")
            monitoring.append("Seguimiento psiquiátrico")
        }
        
        if profile.stressLevel == .veryHigh {
            if level.rawValue < RiskLevel.moderate.rawValue {
                level = .moderate
            }
            factors.append("Estrés muy alto")
            recommendations.append("Manejo del estrés")
            recommendations.append("Evaluación psicológica")
            monitoring.append("Monitoreo de salud mental")
            monitoring.append("Seguimiento psicológico")
        }
        
        return PregnancyRisk(level: level, factors: factors, recommendations: recommendations, monitoring: monitoring)
    }
    
    // MARK: - Medication Risk
    private static func evaluateMedicationRisk(profile: ComprehensivePatientProfile) -> PregnancyRisk {
        var factors: [String] = []
        var recommendations: [String] = []
        var monitoring: [String] = []
        var level: RiskLevel = .low
        
        let interactions = profile.getMedicationInteractions()
        
        for interaction in interactions {
            switch interaction.severity {
            case .contraindicated:
                level = .veryHigh
                factors.append("Medicamento contraindicado: \(interaction.medication.name)")
                recommendations.append("Cambiar medicación si es posible")
                recommendations.append("Evitar anticonceptivos hormonales")
                monitoring.append("Monitoreo de eficacia anticonceptiva")
                
            case .major:
                if level.rawValue < RiskLevel.high.rawValue {
                    level = .high
                }
                factors.append("Interacción mayor: \(interaction.medication.name)")
                recommendations.append("Considerar cambio de medicación")
                recommendations.append("Usar método de barrera adicional")
                monitoring.append("Monitoreo de eficacia anticonceptiva")
                
            case .moderate:
                if level.rawValue < RiskLevel.moderate.rawValue {
                    level = .moderate
                }
                factors.append("Interacción moderada: \(interaction.medication.name)")
                recommendations.append("Monitorear eficacia anticonceptiva")
                monitoring.append("Control de efectos secundarios")
                
            case .minor:
                if level.rawValue < RiskLevel.low.rawValue {
                    level = .low
                }
                factors.append("Interacción menor: \(interaction.medication.name)")
                recommendations.append("Monitorear efectos secundarios")
                
            case .none:
                break
            }
        }
        
        return PregnancyRisk(level: level, factors: factors, recommendations: recommendations, monitoring: monitoring)
    }
    
    // MARK: - Public Helper Methods
    
    static func getHighRiskCategories() -> [String] {
        return [
            "Edad < 18 o ≥ 40 años",
            "Hipertensión no controlada",
            "Diabetes mellitus",
            "Enfermedad cardiovascular",
            "Historia de cáncer de mama",
            "Historia de trombosis",
            "Enfermedad hepática",
            "Embarazo ectópico previo",
            "Uso de drogas",
            "Consumo excesivo de alcohol"
        ]
    }
    
    static func getModerateRiskCategories() -> [String] {
        return [
            "Edad 35-39 años",
            "Migraña con aura",
            "Obesidad",
            "Múltiples abortos",
            "Múltiples cesáreas",
            "Parto pretérmino previo",
            "Tabaquismo",
            "Estrés muy alto"
        ]
    }
    
    static func getRecommendedMonitoring() -> [String] {
        return [
            "Presión arterial",
            "Glucosa en sangre",
            "Función hepática",
            "Función renal",
            "Coagulación",
            "Función tiroidea",
            "Mamografía",
            "Citología cervical"
        ]
    }
}
