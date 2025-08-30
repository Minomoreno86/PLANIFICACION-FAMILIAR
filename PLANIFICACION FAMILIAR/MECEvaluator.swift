//
//  MECEvaluator.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import Foundation
import SwiftUI

// MARK: - MEC Evaluation Engine
class MECEvaluator {
    
    static func evaluate(profile: TempPatientProfile) -> [TempMECDecisionResult] {
        var results: [TempMECDecisionResult] = []
        
        // Evaluate each contraceptive method
        for method in TempContraceptiveMethod.allCases {
            let result = evaluateMethod(method, for: profile)
            results.append(result)
        }
        
        return results
    }
    
    private static func evaluateMethod(_ method: TempContraceptiveMethod, for profile: TempPatientProfile) -> TempMECDecisionResult {
        let conditions = profile.getActiveMedicalConditions()
        
        // Get MEC category based on conditions and method
        let mecCategory = determineMECCategory(method: method, conditions: conditions, profile: profile)
        
        // Generate reasons and contraindications
        let (reasons, contraindications, precautions, supportingConditions) = generateClinicalDetails(
            method: method,
            conditions: conditions,
            profile: profile,
            mecCategory: mecCategory
        )
        
        return TempMECDecisionResult(
            method: method,
            mec: mecCategory,
            reasons: reasons,
            citations: getCurrentCitations(),
            contraindications: contraindications,
            precautions: precautions,
            supportingConditions: supportingConditions
        )
    }
    
    private static func determineMECCategory(method: TempContraceptiveMethod, conditions: [String], profile: TempPatientProfile) -> TempMECCategory {
        
        // MEC 4 (Contraindicated) conditions
        if hasMEC4Conditions(method: method, conditions: conditions, profile: profile) {
            return .category4
        }
        
        // MEC 3 (Risks outweigh benefits) conditions
        if hasMEC3Conditions(method: method, conditions: conditions, profile: profile) {
            return .category3
        }
        
        // MEC 2 (Benefits outweigh risks) conditions
        if hasMEC2Conditions(method: method, conditions: conditions, profile: profile) {
            return .category2
        }
        
        // MEC 1 (No restrictions)
        return .category1
    }
    
    private static func hasMEC4Conditions(method: TempContraceptiveMethod, conditions: [String], profile: TempPatientProfile) -> Bool {
        switch method {
        case .coc_2ndGen:
            return conditions.contains("hypertension_uncontrolled") || 
                   conditions.contains("migraine_with_aura") ||
                   conditions.contains("vte_disorders") ||
                   conditions.contains("cardiovascular_disease") ||
                   conditions.contains("liver_disease")
        case .implant, .pop, .dmpa:
            return conditions.contains("vte_disorders") ||
                   conditions.contains("liver_disease")
        case .cuIUD, .lngIUD:
            return conditions.contains("liver_disease") // Severe liver disease contraindicates IUDs
        }
    }
    
    private static func hasMEC3Conditions(method: TempContraceptiveMethod, conditions: [String], profile: TempPatientProfile) -> Bool {
        switch method {
        case .coc_2ndGen:
            return conditions.contains("smoking") && profile.age > 35
        case .implant, .pop, .dmpa:
            return conditions.contains("smoking") && profile.age > 35
        case .cuIUD, .lngIUD:
            return false
        }
    }
    
    private static func hasMEC2Conditions(method: TempContraceptiveMethod, conditions: [String], profile: TempPatientProfile) -> Bool {
        switch method {
        case .coc_2ndGen:
            return conditions.contains("smoking") && profile.age <= 35
        case .implant, .pop, .dmpa:
            return conditions.contains("smoking") && profile.age <= 35
        case .cuIUD, .lngIUD:
            return false
        }
    }
    
    private static func generateClinicalDetails(method: TempContraceptiveMethod, conditions: [String], profile: TempPatientProfile, mecCategory: TempMECCategory) -> ([String], [String], [String], [String]) {
        
        var reasons: [String] = []
        var contraindications: [String] = []
        var precautions: [String] = []
        var supportingConditions: [String] = []
        
        // Generate reasons based on MEC category
        switch mecCategory {
        case .category1:
            reasons.append("Sin restricciones médicas para el uso de \(method.displayName)")
            supportingConditions.append("Paciente saludable sin contraindicaciones")
            
        case .category2:
            reasons.append("Ventajas generalmente superan los riesgos")
            if conditions.contains("smoking") && profile.age <= 35 {
                precautions.append("Fumadora ≤35 años - monitoreo recomendado")
            }
            
        case .category3:
            reasons.append("Riesgos generalmente superan las ventajas")
            if conditions.contains("smoking") && profile.age > 35 {
                contraindications.append("Fumadora >35 años - alto riesgo cardiovascular")
            }
            
        case .category4:
            reasons.append("Riesgo inaceptable para la salud")
            if conditions.contains("hypertension_uncontrolled") {
                contraindications.append("Hipertensión no controlada - riesgo cardiovascular elevado")
            }
            if conditions.contains("migraine_with_aura") {
                contraindications.append("Migraña con aura - riesgo de accidente cerebrovascular")
            }
            if conditions.contains("vte_disorders") {
                contraindications.append("Historia de trombosis - riesgo de eventos tromboembólicos")
            }
        }
        
        // Add method-specific considerations
        switch method {
        case .coc_2ndGen:
            if mecCategory == .category1 {
                supportingConditions.append("Método altamente efectivo con buen perfil de seguridad")
            }
        case .cuIUD:
            supportingConditions.append("Método no hormonal - sin efectos sistémicos")
        case .lngIUD:
            supportingConditions.append("Método de larga duración con alta efectividad")
        case .implant:
            supportingConditions.append("Método de larga duración con alta efectividad")
        case .pop:
            supportingConditions.append("Método hormonal con menor riesgo cardiovascular")
        case .dmpa:
            supportingConditions.append("Método inyectable de larga duración")
        }
        
        return (reasons, contraindications, precautions, supportingConditions)
    }
    
    // MARK: - Current Citations
    private static func getCurrentCitations() -> [String] {
        let guidelines = ClinicalGuidelinesManager.shared.getCurrentGuidelines()
        return guidelines.prefix(3).map { "\($0.name) (\($0.year))" }
    }
}
