//
//  RecommendationAgent.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import Foundation
import SwiftData

/// Agent responsible for ranking contraceptive methods and generating recommendations
@MainActor
final class RecommendationAgent: ObservableObject {
    private let mecDecisionAgent: MECDecisionAgent
    private let evidenceAgent: EvidenceAgent
    private let modelContext: ModelContext
    
    init(mecDecisionAgent: MECDecisionAgent, evidenceAgent: EvidenceAgent, modelContext: ModelContext) {
        self.mecDecisionAgent = mecDecisionAgent
        self.evidenceAgent = evidenceAgent
        self.modelContext = modelContext
    }
    
    // MARK: - Recommendation Generation
    
    /// Generate comprehensive contraceptive recommendations for a patient
    func generateRecommendations(for profile: PatientProfile) async -> RecommendationResult {
        // 1. Get MEC evaluations for all methods
        let mecResults = await mecDecisionAgent.evaluateAllMethods(for: profile)
        
        // 2. Filter and rank methods
        let safeRecommendations = filterSafeMethods(mecResults)
        let alternatives = filterAlternatives(mecResults)
        
        // 3. Apply preference matching
        let rankedRecommendations = rankByPreferences(safeRecommendations, preferences: profile.preferences)
        let rankedAlternatives = rankByPreferences(alternatives, preferences: profile.preferences)
        
        // 4. Generate detailed recommendations with pros/cons
        let detailedRecommendations = await generateDetailedRecommendations(rankedRecommendations, for: profile)
        let detailedAlternatives = await generateDetailedRecommendations(rankedAlternatives, for: profile)
        
        // 5. Save to database
        await saveRecommendations(detailedRecommendations + detailedAlternatives, for: profile)
        
        return RecommendationResult(
            primaryRecommendations: Array(detailedRecommendations.prefix(3)),
            alternatives: Array(detailedAlternatives.prefix(3)),
            riskProfile: mecDecisionAgent.calculateRiskProfile(for: profile),
            allEvaluations: mecResults
        )
    }
    
    // MARK: - Method Filtering
    
    /// Filter methods that are MEC Category 1-2 (recommended)
    private func filterSafeMethods(_ mecResults: [MECDecisionResult]) -> [MECDecisionResult] {
        return mecResults.filter { $0.isRecommended }
            .sorted { $0.mec.rawValue < $1.mec.rawValue }
    }
    
    /// Filter methods that are MEC Category 3-4 (alternatives/contraindicated)
    private func filterAlternatives(_ mecResults: [MECDecisionResult]) -> [MECDecisionResult] {
        return mecResults.filter { !$0.isRecommended && !$0.isContraindicated }
            .sorted { $0.mec.rawValue < $1.mec.rawValue }
    }
    
    // MARK: - Preference Matching
    
    /// Rank methods based on patient preferences
    private func rankByPreferences(_ results: [MECDecisionResult], preferences: [String]?) -> [MECDecisionResult] {
        guard let preferences = preferences, !preferences.isEmpty else {
            return results
        }
        
        return results.sorted { (first, second) -> Bool in
            let firstScore = calculatePreferenceScore(method: first.method, preferences: preferences)
            let secondScore = calculatePreferenceScore(method: second.method, preferences: preferences)
            
            if firstScore != secondScore {
                return firstScore > secondScore
            }
            
            // If preference scores are equal, prioritize lower MEC category
            return first.mec.rawValue < second.mec.rawValue
        }
    }
    
    /// Calculate preference matching score for a method
    private func calculatePreferenceScore(method: ContraceptiveMethod, preferences: [String]) -> Int {
        var score = 0
        
        for preference in preferences {
            switch preference.lowercased() {
            case "nonhormonal", "no hormonal":
                if !method.isHormonal { score += 3 }
            case "longacting", "larga duracion":
                if [.implant, .lngIUD, .cuIUD].contains(method) { score += 3 }
            case "reversible", "reversible":
                if method != .dmpa { score += 1 } // DMPA has delayed fertility return
            case "bleedingcontrol", "control sangrado":
                if [.coc_2ndGen, .coc_3rdGen, .lngIUD, .ring, .patch].contains(method) { score += 2 }
            case "dailyuse", "uso diario":
                if [.coc_1stGen, .coc_2ndGen, .coc_3rdGen, .coc_4thGen, .pop].contains(method) { score += 1 }
            case "setandforget", "colocar y olvidar":
                if [.implant, .lngIUD, .cuIUD].contains(method) { score += 3 }
            case "barrier", "barrera":
                if [.condom, .femaleCondom, .diaphragm].contains(method) { score += 3 }
            case "natural", "natural":
                if method == .fertility { score += 3 }
            default:
                break
            }
        }
        
        return score
    }
    
    // MARK: - Detailed Recommendation Generation
    
    /// Generate detailed recommendations with pros, cons, and explanations
    private func generateDetailedRecommendations(_ results: [MECDecisionResult], for profile: PatientProfile) async -> [DetailedRecommendation] {
        var detailedRecommendations: [DetailedRecommendation] = []
        
        for result in results {
            let pros = generatePros(for: result.method, profile: profile)
            let cons = generateCons(for: result.method, profile: profile)
            let explanation = generateExplanation(for: result)
            let practicalInfo = generatePracticalInfo(for: result.method)
            
            let detailed = DetailedRecommendation(
                method: result.method,
                mec: result.mec,
                reasons: result.reasons,
                pros: pros,
                cons: cons,
                explanation: explanation,
                practicalInfo: practicalInfo,
                citations: result.citations,
                recommendationStrength: calculateRecommendationStrength(result, profile: profile)
            )
            
            detailedRecommendations.append(detailed)
        }
        
        return detailedRecommendations
    }
    
    /// Generate pros for a contraceptive method
    private func generatePros(for method: ContraceptiveMethod, profile: PatientProfile) -> [String] {
        var pros: [String] = []
        
        switch method {
        case .coc_2ndGen, .coc_3rdGen:
            pros.append("Excelente control del ciclo menstrual")
            pros.append("Reducción del acné y síndrome premenstrual")
            pros.append("Protección contra cáncer de ovario y endometrio")
            if profile.age < 35 { pros.append("Alta eficacia (>99% con uso perfecto)") }
            
        case .pop:
            pros.append("Seguro durante la lactancia")
            pros.append("No contiene estrógenos")
            if profile.migraineAura == true { pros.append("Seguro con migraña con aura") }
            
        case .implant:
            pros.append("Máxima eficacia (>99.9%)")
            pros.append("Duración de 3 años")
            pros.append("Rapidez en retorno de fertilidad")
            pros.append("Colocación simple y reversible")
            
        case .lngIUD:
            pros.append("Duración de 5 años")
            pros.append("Reducción significativa del sangrado")
            pros.append("Tratamiento de menorragia")
            pros.append("Mínima absorción sistémica")
            
        case .cuIUD:
            pros.append("Duración de 10 años")
            pros.append("Sin hormonas")
            pros.append("Anticoncepción de emergencia")
            pros.append("Costo-efectivo a largo plazo")
            
        case .condom:
            pros.append("Protección contra ITS/VIH")
            pros.append("Sin efectos sistémicos")
            pros.append("Disponible sin prescripción")
            pros.append("Control masculino de la anticoncepción")
            
        default:
            pros.append("Método anticonceptivo efectivo")
        }
        
        return pros
    }
    
    /// Generate cons for a contraceptive method
    private func generateCons(for method: ContraceptiveMethod, profile: PatientProfile) -> [String] {
        var cons: [String] = []
        
        switch method {
        case .coc_1stGen, .coc_2ndGen, .coc_3rdGen, .coc_4thGen:
            cons.append("Requiere toma diaria")
            cons.append("Posible náusea inicial")
            if profile.age >= 35 && profile.smoker {
                cons.append("Contraindicado por edad y tabaquismo")
            }
            
        case .pop:
            cons.append("Requiere toma muy puntual")
            cons.append("Posible sangrado irregular")
            
        case .implant:
            cons.append("Posible sangrado irregular")
            cons.append("Requiere procedimiento para colocación/remoción")
            
        case .lngIUD:
            cons.append("Posible dolor en inserción")
            cons.append("Riesgo bajo de expulsión")
            
        case .cuIUD:
            cons.append("Posible aumento del sangrado inicial")
            cons.append("Posible dolor menstrual")
            
        case .condom:
            cons.append("Requiere uso en cada relación")
            cons.append("Posible reducción de sensibilidad")
            
        default:
            break
        }
        
        return cons
    }
    
    /// Generate explanation for MEC decision
    private func generateExplanation(for result: MECDecisionResult) -> String {
        let categoryName = result.mec.displayName
        let reasonsText = result.reasons.joined(separator: ". ")
        
        return "Este método es \(categoryName) para su perfil médico. \(reasonsText)"
    }
    
    /// Generate practical information
    private func generatePracticalInfo(for method: ContraceptiveMethod) -> PracticalInfo {
        switch method {
        case .coc_2ndGen, .coc_3rdGen:
            return PracticalInfo(
                efficacy: ">99% uso perfecto, 91% uso típico",
                duration: "Mientras se tome diariamente",
                fertilityReturn: "Inmediato al suspender",
                cost: "Moderado",
                maintenance: "Toma diaria a la misma hora"
            )
            
        case .implant:
            return PracticalInfo(
                efficacy: ">99.9%",
                duration: "3 años",
                fertilityReturn: "1-3 meses",
                cost: "Alto inicial, costo-efectivo",
                maintenance: "Sin mantenimiento"
            )
            
        case .lngIUD:
            return PracticalInfo(
                efficacy: ">99%",
                duration: "5 años",
                fertilityReturn: "1-12 meses",
                cost: "Alto inicial, muy costo-efectivo",
                maintenance: "Revisión anual"
            )
            
        default:
            return PracticalInfo(
                efficacy: "Variable",
                duration: "Variable",
                fertilityReturn: "Variable",
                cost: "Variable",
                maintenance: "Consulte con su médico"
            )
        }
    }
    
    /// Calculate recommendation strength
    private func calculateRecommendationStrength(_ result: MECDecisionResult, profile: PatientProfile) -> RecommendationStrength {
        if result.mec == .category1 {
            return .strong
        } else if result.mec == .category2 {
            return .moderate
        } else if result.mec == .category3 {
            return .weak
        } else {
            return .contraindicated
        }
    }
    
    // MARK: - Database Operations
    
    /// Save recommendations to database
    private func saveRecommendations(_ recommendations: [DetailedRecommendation], for profile: PatientProfile) async {
        for recommendation in recommendations {
            let methodRec = MethodRecommendation(
                methodCode: recommendation.method.rawValue,
                mec: recommendation.mec.rawValue,
                rationale: recommendation.explanation,
                profileID: profile.id
            )
            
            methodRec.pros = recommendation.pros.joined(separator: "; ")
            methodRec.cons = recommendation.cons.joined(separator: "; ")
            
            // Encode citations as JSON
            if let citationsData = try? JSONEncoder().encode(recommendation.citations),
               let citationsString = String(data: citationsData, encoding: .utf8) {
                methodRec.citationsJSON = citationsString
            }
            
            modelContext.insert(methodRec)
        }
        
        try? modelContext.save()
    }
}

// MARK: - Supporting Structures

struct RecommendationResult {
    let primaryRecommendations: [DetailedRecommendation]
    let alternatives: [DetailedRecommendation]
    let riskProfile: ContraceptiveRiskProfile
    let allEvaluations: [MECDecisionResult]
}

struct DetailedRecommendation {
    let method: ContraceptiveMethod
    let mec: MECCategory
    let reasons: [String]
    let pros: [String]
    let cons: [String]
    let explanation: String
    let practicalInfo: PracticalInfo
    let citations: [Citation]
    let recommendationStrength: RecommendationStrength
}

struct PracticalInfo {
    let efficacy: String
    let duration: String
    let fertilityReturn: String
    let cost: String
    let maintenance: String
}

enum RecommendationStrength: String, CaseIterable {
    case strong = "strong"
    case moderate = "moderate"
    case weak = "weak"
    case contraindicated = "contraindicated"
    
    var displayName: String {
        switch self {
        case .strong: return "Fuertemente Recomendado"
        case .moderate: return "Recomendado"
        case .weak: return "Considerar Alternativas"
        case .contraindicated: return "Contraindicado"
        }
    }
    
    var color: String {
        switch self {
        case .strong: return "#28a745"
        case .moderate: return "#17a2b8"
        case .weak: return "#ffc107"
        case .contraindicated: return "#dc3545"
        }
    }
}