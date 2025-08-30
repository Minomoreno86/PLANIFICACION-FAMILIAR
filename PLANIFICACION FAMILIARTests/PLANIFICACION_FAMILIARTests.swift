//
//  GyneviaTests.swift
//  Gynevia - Evidence-based Family Planning Tests
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import Testing
import SwiftData
@testable import PLANIFICACION_FAMILIAR

@MainActor
struct GyneviaTests {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var evidenceAgent: EvidenceAgent!
    var mecDecisionAgent: MECDecisionAgent!
    var recommendationAgent: RecommendationAgent!
    
    init() async throws {
        // Create in-memory model container for testing
        let schema = Schema([
            PatientProfile.self,
            MethodRecommendation.self,
            EvidenceSnippet.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: [modelConfiguration])
        modelContext = modelContainer.mainContext
        
        // Initialize agents
        evidenceAgent = EvidenceAgent(modelContext: modelContext)
        mecDecisionAgent = MECDecisionAgent(evidenceAgent: evidenceAgent, modelContext: modelContext)
        recommendationAgent = RecommendationAgent(
            mecDecisionAgent: mecDecisionAgent,
            evidenceAgent: evidenceAgent,
            modelContext: modelContext
        )
        
        // Populate test evidence
        try await evidenceAgent.collectEvidence()
    }
    
    // MARK: - Critical MEC Decision Tests
    
    /// Test: Migraine with aura should contraindicate CHC (Category 4)
    @Test("Migraine with aura contraindicates CHC", .tags(.mecDecision, .criticalPath))
    func migraineWithAuraContraindicatesCHC() async throws {
        let tests = try await GyneviaTests()
        
        // Given: Patient with migraine with aura
        let profile = PatientProfile(age: 25)
        profile.migraineAura = true
        
        // When: Evaluating combined hormonal contraceptives
        let cocResult = await tests.mecDecisionAgent.evaluateMethod(.coc_3rdGen, for: profile)
        let patchResult = await tests.mecDecisionAgent.evaluateMethod(.patch, for: profile)
        let ringResult = await tests.mecDecisionAgent.evaluateMethod(.ring, for: profile)
        
        // Then: All CHC methods should be Category 4
        #expect(cocResult.mec == .category4, "COC should be Category 4 with migraine with aura")
        #expect(patchResult.mec == .category4, "Patch should be Category 4 with migraine with aura")
        #expect(ringResult.mec == .category4, "Ring should be Category 4 with migraine with aura")
        
        // And: Should have appropriate reasoning
        #expect(cocResult.reasons.contains { $0.contains("migraña con aura") },
               "Should mention migraine with aura in reasoning")
        #expect(cocResult.isContraindicated, "Should be marked as contraindicated")
    }
    
    /// Test: Age ≥35 + smoking should contraindicate CHC (Category 4)
    @Test("Age 35+ and smoking contraindicates CHC", .tags(.mecDecision, .criticalPath))
    func age35PlusSmokingContraindicatesCHC() async throws {
        let tests = try await GyneviaTests()
        
        // Given: Patient aged 35+ who smokes
        let profile = PatientProfile(age: 37)
        profile.smoker = true
        
        // When: Evaluating CHC
        let result = await tests.mecDecisionAgent.evaluateMethod(.coc_2ndGen, for: profile)
        
        // Then: Should be Category 4
        #expect(result.mec == .category4, "CHC should be Category 4 for smoker ≥35")
        #expect(result.reasons.contains { $0.contains("Fumadora ≥35") },
               "Should mention age and smoking in reasoning")
    }
    
    /// Test: Postpartum <21 days should contraindicate CHC (Category 4)
    @Test("Early postpartum contraindicates CHC", .tags(.mecDecision, .criticalPath))
    func earlyPostpartumContraindicatesCHC() async throws {
        let tests = try await GyneviaTests()
        
        // Given: Patient 15 days postpartum
        let profile = PatientProfile(age: 28)
        profile.postpartumDays = 15
        
        // When: Evaluating CHC
        let result = await tests.mecDecisionAgent.evaluateMethod(.coc_3rdGen, for: profile)
        
        // Then: Should be Category 4
        #expect(result.mec == .category4, "CHC should be Category 4 <21 days postpartum")
        #expect(result.reasons.contains { $0.contains("Posparto <21") },
               "Should mention postpartum timing")
    }
    
    /// Test: VTE history should contraindicate CHC but allow progestin-only
    @Test("VTE history affects method eligibility correctly", .tags(.mecDecision, .criticalPath))
    func vteHistoryMECCategories() async throws {
        let tests = try await GyneviaTests()
        
        // Given: Patient with VTE history
        let profile = PatientProfile(age: 30)
        profile.vteHistory = true
        
        // When: Evaluating different methods
        let chcResult = await tests.mecDecisionAgent.evaluateMethod(.coc_3rdGen, for: profile)
        let popResult = await tests.mecDecisionAgent.evaluateMethod(.pop, for: profile)
        let implantResult = await tests.mecDecisionAgent.evaluateMethod(.implant, for: profile)
        
        // Then: CHC should be Category 4, progestin-only safer
        #expect(chcResult.mec == .category4, "CHC should be Category 4 with VTE history")
        #expect(popResult.mec.rawValue <= 2, "POP should be safer (≤Category 2) with VTE history")
        #expect(implantResult.mec.rawValue <= 2, "Implant should be safer with VTE history")
    }
    
    /// Test: Breastfeeding should make progestin-only Category 2
    @Test("Breastfeeding affects progestin-only methods", .tags(.mecDecision))
    func breastfeedingProgestinOnly() async throws {
        let tests = try await GyneviaTests()
        
        // Given: Breastfeeding patient
        let profile = PatientProfile(age: 25)
        profile.breastfeeding = true
        
        // When: Evaluating progestin-only methods
        let popResult = await tests.mecDecisionAgent.evaluateMethod(.pop, for: profile)
        let implantResult = await tests.mecDecisionAgent.evaluateMethod(.implant, for: profile)
        
        // Then: Should be Category 2
        #expect(popResult.mec == .category2, "POP should be Category 2 during breastfeeding")
        #expect(implantResult.mec == .category2, "Implant should be Category 2 during breastfeeding")
        #expect(popResult.reasons.contains { $0.contains("Lactancia") },
               "Should mention breastfeeding in reasoning")
    }
    
    /// Test: Active liver disease should contraindicate hormonal methods
    @Test("Active liver disease affects hormonal methods", .tags(.mecDecision, .criticalPath))
    func activeLiverDiseaseHormonalMethods() async throws {
        let tests = try await GyneviaTests()
        
        // Given: Patient with active liver disease
        let profile = PatientProfile(age: 35)
        profile.hepaticActive = true
        
        // When: Evaluating hormonal vs non-hormonal methods
        let chcResult = await tests.mecDecisionAgent.evaluateMethod(.coc_2ndGen, for: profile)
        let popResult = await tests.mecDecisionAgent.evaluateMethod(.pop, for: profile)
        let cuIUDResult = await tests.mecDecisionAgent.evaluateMethod(.cuIUD, for: profile)
        
        // Then: Hormonal methods should be high category, non-hormonal safer
        #expect(chcResult.mec == .category4, "CHC should be Category 4 with active liver disease")
        #expect(popResult.mec.rawValue >= 3, "POP should be Category 3+ with liver disease")
        #expect(cuIUDResult.mec.rawValue <= 2, "Copper IUD should be safer with liver disease")
    }
    
    /// Test: Uterine anomaly/active STI should contraindicate IUD insertion
    @Test("Uterine anomaly/STI contraindicates IUD", .tags(.mecDecision, .criticalPath))
    func uterineAnomalySTIContraindicatesIUD() async throws {
        let tests = try await GyneviaTests()
        
        // Given: Patient with uterine anomaly or active STI
        let profile = PatientProfile(age: 28)
        profile.uterineAnomalyOrActiveSTI = true
        
        // When: Evaluating IUD methods
        let lngIUDResult = await tests.mecDecisionAgent.evaluateMethod(.lngIUD, for: profile)
        let cuIUDResult = await tests.mecDecisionAgent.evaluateMethod(.cuIUD, for: profile)
        
        // Then: Both IUDs should be Category 4
        #expect(lngIUDResult.mec == .category4, "LNG-IUD should be Category 4 with uterine anomaly/STI")
        #expect(cuIUDResult.mec == .category4, "Copper IUD should be Category 4 with uterine anomaly/STI")
    }
    
    // MARK: - Recommendation Engine Tests
    
    /// Test: Healthy young woman should get appropriate recommendations
    @Test("Healthy young woman gets appropriate recommendations", .tags(.recommendation))
    func healthyYoungWomanRecommendations() async throws {
        let tests = try await GyneviaTests()
        
        // Given: Healthy 22-year-old non-smoker
        let profile = PatientProfile(age: 22)
        profile.smoker = false
        
        // When: Generating recommendations
        let result = await tests.recommendationAgent.generateRecommendations(for: profile)
        
        // Then: Should have primary recommendations (MEC 1-2)
        #expect(!result.primaryRecommendations.isEmpty, "Should have primary recommendations")
        #expect(result.primaryRecommendations.allSatisfy { $0.mec.isRecommended },
               "All primary recommendations should be MEC 1-2")
        
        // And: Should include variety of safe methods
        let methodCodes = result.primaryRecommendations.map { $0.method }
        #expect(methodCodes.contains(.coc_2ndGen) || methodCodes.contains(.coc_3rdGen),
               "Should include CHC options for healthy young woman")
    }
    
    /// Test: High-risk patient should get limited, safer recommendations
    @Test("High-risk patient gets safer recommendations", .tags(.recommendation, .criticalPath))
    func highRiskPatientRecommendations() async throws {
        let tests = try await GyneviaTests()
        
        // Given: High-risk patient (age 40, smoker, hypertension)
        let profile = PatientProfile(age: 40)
        profile.smoker = true
        profile.hypertensionUncontrolled = true
        
        // When: Generating recommendations
        let result = await tests.recommendationAgent.generateRecommendations(for: profile)
        
        // Then: Should have limited safe options
        let safeHormonalMethods = result.primaryRecommendations.filter { $0.method.isHormonal && $0.method.containsEstrogen }
        #expect(safeHormonalMethods.isEmpty, "Should not recommend estrogen-containing methods for high-risk patient")
        
        // And: Should recommend non-hormonal or progestin-only methods
        let safeMethods = result.primaryRecommendations.map { $0.method }
        #expect(safeMethods.contains(.cuIUD) || safeMethods.contains(.condom),
               "Should recommend non-hormonal methods for high-risk patient")
    }
    
    // MARK: - Evidence and Safety Tests
    
    /// Test: Evidence search functionality
    @Test("Evidence search works correctly", .tags(.evidence))
    func evidenceSearch() async throws {
        let tests = try await GyneviaTests()
        
        // When: Searching for migraine evidence
        let migrainResults = tests.evidenceAgent.searchEvidence(query: "migraine aura")
        
        // Then: Should find relevant evidence
        #expect(!migrainResults.isEmpty, "Should find migraine evidence")
        #expect(migrainResults.first?.snippet.contains("aura") ?? false,
               "Should contain relevant content")
    }
    
    /// Test: Red flag detection for minors
    @Test("Red flag detection works for minors", .tags(.safety, .criticalPath))
    func redFlagDetectionMinors() {
        // Given: Minor patient
        let profile = PatientProfile(age: 15)
        let safetyAgent = SafetyEthicsAgent()
        
        // When: Detecting red flags
        let redFlags = safetyAgent.detectRedFlags(profile: profile)
        
        // Then: Should detect age restriction
        #expect(!redFlags.isEmpty, "Should detect red flags for minor")
        #expect(redFlags.contains { $0.type == .ageRestriction },
               "Should detect age restriction red flag")
    }
}

// MARK: - Test Tags
extension Tag {
    @Tag static var mecDecision: Self
    @Tag static var recommendation: Self
    @Tag static var evidence: Self
    @Tag static var safety: Self
    @Tag static var criticalPath: Self
}
