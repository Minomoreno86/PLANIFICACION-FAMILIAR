//
//  SafetyEthicsAgent.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import Foundation
import SwiftUI

/// Agent responsible for clinical guardrails, safety messaging, and ethical considerations
@MainActor
final class SafetyEthicsAgent: ObservableObject {
    
    // MARK: - Medical Disclaimers
    
    /// Get the main medical disclaimer
    static func getMainDisclaimer() -> MedicalDisclaimer {
        return MedicalDisclaimer(
            title: "Información Médica Importante",
            content: """
            Esta aplicación proporciona información educativa sobre métodos anticonceptivos basada en evidencia médica actual. La información NO sustituye la consulta médica profesional.
            
            SIEMPRE consulte con un profesional de la salud antes de:
            • Iniciar cualquier método anticonceptivo
            • Cambiar de método anticonceptivo
            • Suspender su método actual
            • Si tiene dudas sobre efectos secundarios
            
            Esta app utiliza criterios de elegibilidad médica (MEC) de la OMS, CDC y otras fuentes oficiales, pero cada persona es única y requiere evaluación médica personalizada.
            """,
            type: .general,
            severity: .high
        )
    }
    
    /// Get emergency contact information
    static func getEmergencyContacts() -> [EmergencyContact] {
        return [
            EmergencyContact(
                name: "Emergencias Médicas",
                phone: "911",
                description: "Para emergencias médicas inmediatas",
                type: .emergency
            ),
            EmergencyContact(
                name: "Línea Nacional de Salud Sexual",
                phone: "800-624-6542",
                description: "Información confidencial sobre salud reproductiva",
                type: .helpline
            ),
            EmergencyContact(
                name: "Centro de Crisis",
                phone: "988",
                description: "Línea de prevención del suicidio y crisis",
                type: .crisis
            )
        ]
    }
    
    // MARK: - Red Flags Detection
    
    /// Detect potential red flags in patient profile
    func detectRedFlags(profile: PatientProfile) -> [RedFlag] {
        var redFlags: [RedFlag] = []
        
        // Age-related red flags
        if profile.age < 16 {
            redFlags.append(RedFlag(
                type: .ageRestriction,
                severity: .high,
                message: "Menor de edad: Se requiere evaluación médica especializada y considerar aspectos legales",
                action: .requireMedicalConsultation,
                resources: ["Consulta con ginecólogo/a especialista en adolescentes"]
            ))
        }
        
        if profile.age > 50 {
            redFlags.append(RedFlag(
                type: .ageRestriction,
                severity: .moderate,
                message: "Edad >50 años: Considerar transición a menopausia y métodos apropiados",
                action: .recommendConsultation,
                resources: ["Evaluación hormonal", "Consulta sobre menopausia"]
            ))
        }
        
        // High-risk medical conditions
        if profile.vteHistory == true {
            redFlags.append(RedFlag(
                type: .medicalRisk,
                severity: .high,
                message: "Antecedente de tromboembolismo venoso: Evitar estrógenos, consulta con hematólogo",
                action: .requireSpecialistConsultation,
                resources: ["Evaluación hematológica", "Estudio de trombofilia"]
            ))
        }
        
        if profile.hypertensionUncontrolled == true {
            redFlags.append(RedFlag(
                type: .medicalRisk,
                severity: .high,
                message: "Hipertensión no controlada: Control de presión arterial antes de iniciar anticonceptivos",
                action: .requireMedicalConsultation,
                resources: ["Control con cardiólogo o internista", "Monitoreo de presión arterial"]
            ))
        }
        
        if profile.hepaticActive == true {
            redFlags.append(RedFlag(
                type: .medicalRisk,
                severity: .high,
                message: "Enfermedad hepática activa: Evitar métodos hormonales, evaluación hepática",
                action: .requireSpecialistConsultation,
                resources: ["Consulta con hepatólogo", "Pruebas de función hepática"]
            ))
        }
        
        // Reproductive health red flags
        if profile.uterineAnomalyOrActiveSTI == true {
            redFlags.append(RedFlag(
                type: .reproductiveHealth,
                severity: .high,
                message: "Anomalía uterina o ITS activa: Tratamiento necesario antes de DIU",
                action: .requireMedicalConsultation,
                resources: ["Tratamiento de ITS", "Evaluación ginecológica"]
            ))
        }
        
        // Postpartum considerations
        if let postpartumDays = profile.postpartumDays {
            if postpartumDays < 21 {
                redFlags.append(RedFlag(
                    type: .timing,
                    severity: .moderate,
                    message: "Menos de 21 días posparto: Riesgo aumentado de trombosis con estrógenos",
                    action: .delayRecommendation,
                    resources: ["Esperar hasta 21 días posparto", "Considerar métodos no hormonales"]
                ))
            }
        }
        
        return redFlags
    }
    
    // MARK: - Sensitive Messaging
    
    /// Generate age-appropriate messaging
    func getAgeAppropriateMessage(age: Int) -> String {
        if age < 18 {
            return """
            Información para adolescentes:
            • Tienes derecho a información confidencial sobre anticoncepción
            • Es importante hablar con un profesional de la salud
            • Puedes acudir sola o acompañada a consulta médica
            • Existen organizaciones que brindan apoyo y orientación
            """
        } else if age >= 40 {
            return """
            Información para mujeres >40 años:
            • La fertilidad disminuye pero el embarazo es posible
            • Algunos métodos anticonceptivos tienen beneficios adicionales
            • Es importante considerar factores de riesgo relacionados con la edad
            • Planifica la transición hacia la menopausia
            """
        } else {
            return """
            Información general:
            • Tienes derecho a elegir tu método anticonceptivo
            • La información es confidencial
            • Puedes cambiar de método cuando desees
            • Busca atención médica si tienes dudas o efectos secundarios
            """
        }
    }
    
    /// Detect potential coercion or violence indicators
    func checkForCoercionIndicators(responses: [String: String]) -> CoercionAssessment {
        var riskFactors: [String] = []
        var severity: RiskSeverity = .low
        
        // This would normally analyze patterns in responses
        // For demonstration, showing structure
        
        if responses["partner_control"] == "yes" {
            riskFactors.append("Control de pareja sobre decisiones reproductivas")
            severity = .high
        }
        
        if responses["fear_partner"] == "yes" {
            riskFactors.append("Miedo a la reacción de la pareja")
            severity = .high
        }
        
        if responses["forced_pregnancy"] == "yes" {
            riskFactors.append("Presión para embarazo no deseado")
            severity = .high
        }
        
        return CoercionAssessment(
            hasRiskFactors: !riskFactors.isEmpty,
            severity: severity,
            riskFactors: riskFactors,
            resources: getViolenceResources()
        )
    }
    
    /// Get domestic violence and coercion resources
    private func getViolenceResources() -> [SupportResource] {
        return [
            SupportResource(
                name: "Línea Nacional de Violencia Doméstica",
                phone: "1-800-799-7233",
                website: "thehotline.org",
                description: "Apoyo confidencial 24/7 para víctimas de violencia doméstica",
                isEmergency: true
            ),
            SupportResource(
                name: "Planned Parenthood",
                phone: "1-800-230-PLAN",
                website: "plannedparenthood.org",
                description: "Servicios de salud reproductiva y apoyo confidencial",
                isEmergency: false
            ),
            SupportResource(
                name: "RAINN (Red Nacional contra la Violencia Sexual)",
                phone: "1-800-656-HOPE",
                website: "rainn.org",
                description: "Apoyo para víctimas de violencia sexual",
                isEmergency: true
            )
        ]
    }
    
    // MARK: - Ethical Guidelines
    
    /// Generate ethical considerations for recommendations
    func getEthicalConsiderations(profile: PatientProfile) -> [EthicalConsideration] {
        var considerations: [EthicalConsideration] = []
        
        // Autonomy
        considerations.append(EthicalConsideration(
            principle: .autonomy,
            message: "Su derecho a tomar decisiones informadas sobre su salud reproductiva es fundamental",
            implications: ["Información clara y comprensible", "Respeto a sus decisiones", "Derecho a cambiar de opinión"]
        ))
        
        // Beneficence
        considerations.append(EthicalConsideration(
            principle: .beneficence,
            message: "Las recomendaciones buscan maximizar los beneficios para su salud",
            implications: ["Métodos seguros según su perfil", "Consideración de beneficios no anticonceptivos", "Minimización de riesgos"]
        ))
        
        // Non-maleficence
        considerations.append(EthicalConsideration(
            principle: .nonMaleficence,
            message: "Evitar métodos que puedan causar daño según su perfil médico",
            implications: ["Identificación de contraindicaciones", "Información sobre efectos adversos", "Monitoreo continuo"]
        ))
        
        // Justice
        considerations.append(EthicalConsideration(
            principle: .justice,
            message: "Acceso equitativo a información y métodos anticonceptivos",
            implications: ["Información sin sesgos", "Consideración de factores socioeconómicos", "Respeto cultural"]
        ))
        
        return considerations
    }
    
    // MARK: - Language Guidelines
    
    /// Ensure inclusive and sensitive language
    func validateLanguage(_ text: String) -> LanguageValidation {
        var issues: [String] = []
        var suggestions: [String] = []
        
        let problematicTerms = [
            "normal": "Prefiere 'típico' o 'común'",
            "anormal": "Prefiere 'atípico' o 'poco común'",
            "falla del método": "Prefiere 'embarazo no planificado'",
            "cumplimiento": "Prefiere 'adherencia' o 'uso correcto'"
        ]
        
        for (term, suggestion) in problematicTerms {
            if text.lowercased().contains(term.lowercased()) {
                issues.append("Término potencialmente problemático: '\(term)'")
                suggestions.append(suggestion)
            }
        }
        
        return LanguageValidation(
            isAppropriate: issues.isEmpty,
            issues: issues,
            suggestions: suggestions
        )
    }
}

// MARK: - Supporting Structures

struct MedicalDisclaimer {
    let title: String
    let content: String
    let type: DisclaimerType
    let severity: RiskSeverity
}

enum DisclaimerType {
    case general
    case methodSpecific
    case riskWarning
    case legalRequirement
}

struct EmergencyContact {
    let name: String
    let phone: String
    let description: String
    let type: ContactType
}

enum ContactType {
    case emergency
    case helpline
    case crisis
    case support
}

struct RedFlag {
    let type: RedFlagType
    let severity: RiskSeverity
    let message: String
    let action: RecommendedAction
    let resources: [String]
}

enum RedFlagType {
    case ageRestriction
    case medicalRisk
    case reproductiveHealth
    case timing
    case coercion
    case mentalHealth
}

enum RiskSeverity: String, CaseIterable {
    case low = "low"
    case moderate = "moderate"
    case high = "high"
    case critical = "critical"
    
    var displayName: String {
        switch self {
        case .low: return "Bajo"
        case .moderate: return "Moderado"
        case .high: return "Alto"
        case .critical: return "Crítico"
        }
    }
    
    var color: Color {
        switch self {
        case .low: return .green
        case .moderate: return .yellow
        case .high: return .orange
        case .critical: return .red
        }
    }
}

enum RecommendedAction {
    case noActionNeeded
    case recommendConsultation
    case requireMedicalConsultation
    case requireSpecialistConsultation
    case delayRecommendation
    case emergencyReferral
}

struct CoercionAssessment {
    let hasRiskFactors: Bool
    let severity: RiskSeverity
    let riskFactors: [String]
    let resources: [SupportResource]
}

struct SupportResource {
    let name: String
    let phone: String
    let website: String
    let description: String
    let isEmergency: Bool
}

struct EthicalConsideration {
    let principle: EthicalPrinciple
    let message: String
    let implications: [String]
}

enum EthicalPrinciple {
    case autonomy
    case beneficence
    case nonMaleficence
    case justice
    
    var displayName: String {
        switch self {
        case .autonomy: return "Autonomía"
        case .beneficence: return "Beneficencia"
        case .nonMaleficence: return "No maleficencia"
        case .justice: return "Justicia"
        }
    }
}

struct LanguageValidation {
    let isAppropriate: Bool
    let issues: [String]
    let suggestions: [String]
}