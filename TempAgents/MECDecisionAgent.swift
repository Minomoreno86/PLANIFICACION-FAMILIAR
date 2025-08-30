//
//  MECDecisionAgent.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//  Based on WHO Medical Eligibility Criteria for Contraceptive Use, 5th Edition 2015
//

import Foundation
import SwiftData

/// Agent responsible for mapping patient conditions to MEC categories (1-4) by contraceptive method
/// Implements WHO MEC 2015 comprehensive evaluation algorithm
@MainActor
final class MECDecisionAgent: ObservableObject {
    private let evidenceAgent: EvidenceAgent
    private let modelContext: ModelContext
    
    init(evidenceAgent: EvidenceAgent, modelContext: ModelContext) {
        self.evidenceAgent = evidenceAgent
        self.modelContext = modelContext
    }
    
    // MARK: - WHO MEC Decision Engine
    
    /// Evaluate all contraceptive methods for a patient profile using WHO MEC criteria
    func evaluateAllMethods(for profile: PatientProfile) async -> [MECDecisionResult] {
        var results: [MECDecisionResult] = []
        
        let activeConditions = profile.getActiveMedicalConditions()
        
        for method in ContraceptiveMethod.allCases {
            let evaluation = await evaluateMethod(method, for: profile, conditions: activeConditions)
            results.append(evaluation)
        }
        
        // Store evaluation results
        await storeEvaluationResults(results, for: profile)
        
        return results.sorted { $0.mec.rawValue < $1.mec.rawValue }
    }
    
    /// Evaluate a specific contraceptive method using WHO MEC algorithm
    private func evaluateMethod(_ method: ContraceptiveMethod, for profile: PatientProfile, conditions: [WHOMedicalCondition]) async -> MECDecisionResult {
        var finalMEC: MECCategory = .category1
        var contraindications: [WHOMedicalCondition] = []
        var precautions: [WHOMedicalCondition] = []
        var supportingConditions: [WHOMedicalCondition] = []
        var reasons: [String] = []
        var citations: [Citation] = []
        
        // Apply WHO MEC condition-method matrix
        for condition in conditions {
            let mecCategory = WHOMECMatrix.getMECCategory(condition: condition, method: method)
            
            // Take the highest (most restrictive) MEC category
            if mecCategory.rawValue > finalMEC.rawValue {
                finalMEC = mecCategory
            }
            
            // Categorize conditions by risk level
            switch mecCategory {
            case .category4:
                contraindications.append(condition)
                reasons.append("❌ CONTRAINDICADO (MEC 4): \(condition.displayName)")
                
            case .category3:
                precautions.append(condition)
                reasons.append("⚠️ PRECAUCIÓN (MEC 3): \(condition.displayName)")
                
            case .category2:
                precautions.append(condition)
                reasons.append("⚠️ CUIDADO (MEC 2): \(condition.displayName)")
                
            case .category1:
                supportingConditions.append(condition)
            }
        }
        
        // Apply special combination rules per WHO MEC
        let specialEvaluation = applySpecialCombinationRules(method: method, profile: profile)
        if specialEvaluation.mec.rawValue > finalMEC.rawValue {
            finalMEC = specialEvaluation.mec
            reasons.append(contentsOf: specialEvaluation.reasons)
            citations.append(contentsOf: specialEvaluation.citations)
        }
        
        // Get condition-specific citations
        for condition in contraindications + precautions {
            if let conditionCitations = WHOEvidenceCitations.conditionSpecificCitations[condition] {
                citations.append(contentsOf: conditionCitations)
            }
        }
        
        // Add primary WHO MEC citations
        citations.append(contentsOf: WHOEvidenceCitations.primarySources)
        
        // Remove duplicate citations
        let uniqueCitations = Array(Set(citations))
        
        return MECDecisionResult(
            method: method,
            mec: finalMEC,
            reasons: reasons,
            citations: uniqueCitations,
            contraindications: contraindications,
            precautions: precautions,
            supportingConditions: supportingConditions
        )
    }
    
    /// Apply special combination rules from WHO MEC (e.g., age + smoking, multiple risk factors)
    private func applySpecialCombinationRules(method: ContraceptiveMethod, profile: PatientProfile) -> (mec: MECCategory, reasons: [String], citations: [Citation]) {
        var mec: MECCategory = .category1
        var reasons: [String] = []
        var citations: [Citation] = []
        
        // Age 35+ AND Smoking ≥15 cigarettes/day (WHO MEC special rule)
        if profile.hasAge35PlusSmoking() && method.containsEstrogen {
            mec = .category4
            reasons.append("❌ CONTRAINDICADO: Edad ≥35 años + tabaquismo ≥15 cig/día")
            reasons.append("Riesgo cardiovascular inaceptable según WHO MEC 2015")
            
            let smokingCitation = Citation(
                title: "Combined oral contraceptives and cardiovascular disease",
                authors: "Roach RE, et al.",
                journal: "BMJ",
                year: "2015",
                volume: "350",
                pages: "h2135",
                doi: "10.1136/bmj.h2135",
                pmid: "25904906",
                url: "",
                evidenceLevel: .high,
                source: .bmj
            )
            citations.append(smokingCitation)
        }
        
        // Multiple cardiovascular risk factors
        let cvRiskFactors = [
            profile.hypertensionControlled,
            profile.diabetesMellitusType1 || profile.diabetesMellitusType2,
            profile.obesity,
            profile.smoker,
            profile.age35Plus
        ].filter { $0 }.count
        
        if cvRiskFactors >= 2 && method.containsEstrogen {
            if mec.rawValue < MECCategory.category3.rawValue {
                mec = .category3
                reasons.append("⚠️ PRECAUCIÓN: Múltiples factores de riesgo cardiovascular (\(cvRiskFactors))")
                reasons.append("Evaluación clínica individualizada requerida")
            }
        }
        
        // Postpartum timing rules (WHO MEC detailed guidelines)
        if let postpartumDays = profile.postpartumDays {
            let timing = evaluatePostpartumTiming(days: postpartumDays, method: method, breastfeeding: profile.breastfeeding)
            if timing.mec.rawValue > mec.rawValue {
                mec = timing.mec
                reasons.append(contentsOf: timing.reasons)
            }
        }
        
        return (mec, reasons, citations)
    }
    
    /// Evaluate postpartum timing according to WHO MEC detailed guidelines
    private func evaluatePostpartumTiming(days: Int, method: ContraceptiveMethod, breastfeeding: Bool) -> (mec: MECCategory, reasons: [String]) {
        var mec: MECCategory = .category1
        var reasons: [String] = []
        
        if method.containsEstrogen {
            if breastfeeding {
                if days < 42 {
                    mec = .category4
                    reasons.append("❌ CONTRAINDICADO: Anticonceptivos combinados durante lactancia <6 semanas")
                } else if days < 180 {
                    mec = .category3
                    reasons.append("⚠️ PRECAUCIÓN: Anticonceptivos combinados durante lactancia 6 semanas-6 meses")
                }
            } else {
                if days < 21 {
                    mec = .category4
                    reasons.append("❌ CONTRAINDICADO: Anticonceptivos combinados <21 días postparto")
                } else if days < 42 {
                    mec = .category3
                    reasons.append("⚠️ PRECAUCIÓN: Anticonceptivos combinados 21-42 días postparto sin lactancia")
                }
            }
        }
        
        return (mec, reasons)
    }
    
    /// Store evaluation results in the database
    private func storeEvaluationResults(_ results: [MECDecisionResult], for profile: PatientProfile) async {
        for result in results {
            let storedResult = MECEvaluationResult(
                profileID: profile.id,
                methodCode: result.method.rawValue,
                mecCategory: result.mec.rawValue
            )
            
            storedResult.contraindications = result.contraindications.map { $0.displayName }
            storedResult.precautions = result.precautions.map { $0.displayName }
            storedResult.recommendations = generateRecommendations(for: result)
            storedResult.citationIDs = result.citations.map { "\($0.source.rawValue)_\($0.year)_\($0.title.prefix(20))" }
            
            modelContext.insert(storedResult)
        }
        
        try? modelContext.save()
    }
    
    /// Generate clinical recommendations based on MEC evaluation
    private func generateRecommendations(for result: MECDecisionResult) -> [String] {
        var recommendations: [String] = []
        
        switch result.mec {
        case .category1:
            recommendations.append("✅ RECOMENDADO: Método sin restricciones médicas")
            recommendations.append("• Iniciar sin pruebas de laboratorio adicionales")
            recommendations.append("• Seguimiento de rutina según protocolo estándar")
            
        case .category2:
            recommendations.append("✅ GENERALMENTE RECOMENDADO: Ventajas superan riesgos")
            recommendations.append("• Evaluación clínica antes del inicio")
            recommendations.append("• Seguimiento más frecuente durante primeros 3 meses")
            recommendations.append("• Educar sobre signos de alarma")
            
        case .category3:
            recommendations.append("⚠️ USAR CON PRECAUCIÓN: Riesgos generalmente superan ventajas")
            recommendations.append("• Requiere evaluación clínica especializada")
            recommendations.append("• Considerar métodos alternativos como primera línea")
            recommendations.append("• Si se usa: seguimiento médico estricto")
            recommendations.append("• Reevaluar regularmente riesgo-beneficio")
            
        case .category4:
            recommendations.append("❌ NO USAR: Riesgo inaceptable para la salud")
            recommendations.append("• Contraindicación médica absoluta")
            recommendations.append("• Explorar métodos alternativos seguros")
            
            // Suggest safe alternatives based on contraindications
            let safeAlternatives = ContraceptiveMethod.allCases.filter { method in
                let safeMEC = WHOMECMatrix.getMECCategory(condition: result.contraindications.first ?? .hypertensionControlled, method: method)
                return safeMEC == .category1 || safeMEC == .category2
            }
            
            if !safeAlternatives.isEmpty {
                recommendations.append("• Alternativas seguras disponibles:")
                safeAlternatives.prefix(3).forEach { method in
                    recommendations.append("  - \(method.displayName)")
                }
            }
        }
        
        return recommendations
    }
    
    /// Get personalized counseling points based on patient profile
    func getPersonalizedCounseling(for profile: PatientProfile, method: ContraceptiveMethod) -> [String] {
        var counselingPoints: [String] = []
        
        // Method-specific counseling
        switch method {
        case .coc_1stGen, .coc_2ndGen, .coc_3rdGen, .coc_4thGen:
            counselingPoints.append("📋 PÍLDORAS ANTICONCEPTIVAS COMBINADAS:")
            counselingPoints.append("• Tomar diariamente a la misma hora")
            counselingPoints.append("• Eficacia >99% con uso perfecto")
            counselingPoints.append("• Señales de alarma: dolor torácico, disnea, cefalea intensa")
            
        case .cuIUD:
            counselingPoints.append("📋 DIU DE COBRE:")
            counselingPoints.append("• Eficacia >99% por 10-12 años")
            counselingPoints.append("• Puede aumentar flujo menstrual")
            counselingPoints.append("• Señales de alarma: dolor pélvico intenso, fiebre, flujo maloliente")
            
        case .implant:
            counselingPoints.append("📋 IMPLANTE SUBDÉRMICO:")
            counselingPoints.append("• Eficacia >99% por 3 años")
            counselingPoints.append("• Cambios en patrón menstrual son normales")
            counselingPoints.append("• Señales de alarma: dolor en brazo de inserción, signos de infección")
            
        default:
            counselingPoints.append("📋 \(method.displayName.uppercased()):")
        }
        
        // Condition-specific counseling
        if profile.smoker {
            counselingPoints.append("🚭 TABAQUISMO:")
            counselingPoints.append("• Cesación tabáquica reduce significativamente riesgos cardiovasculares")
            counselingPoints.append("• Recursos disponibles para dejar de fumar")
        }
        
        if profile.obesity {
            counselingPoints.append("⚖️ PESO CORPORAL:")
            counselingPoints.append("• Pérdida de peso mejora eficacia anticonceptiva")
            counselingPoints.append("• Reduce riesgos cardiovasculares y metabólicos")
        }
        
        if profile.breastfeeding {
            counselingPoints.append("🤱 LACTANCIA MATERNA:")
            counselingPoints.append("• Métodos solo progestina no afectan producción láctea")
            counselingPoints.append("• Anticonceptivos combinados pueden reducir volumen lácteo")
        }
        
        return counselingPoints
    }
    
    /// Get recommended first-line methods based on patient profile
    func getRecommendedMethods(for profile: PatientProfile) -> [ContraceptiveMethod] {
        let evaluations = Task {
            return await evaluateAllMethods(for: profile)
        }
        
        guard let results = try? evaluations.result.get() else {
            return [.cuIUD, .condom] // Safe fallback
        }
        
        return results
            .filter { $0.mec == .category1 || $0.mec == .category2 }
            .sorted { $0.mec.rawValue < $1.mec.rawValue }
            .map { $0.method }
    }
}