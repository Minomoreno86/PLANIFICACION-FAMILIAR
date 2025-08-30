//
//  EvidenceAgent.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import Foundation
import SwiftData

/// Agent responsible for collecting, normalizing and managing medical evidence
@MainActor
final class EvidenceAgent: ObservableObject {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    // MARK: - Evidence Collection
    
    /// Collect evidence from official medical sources
    func collectEvidence() async throws {
        let seedEvidence = createSeedEvidenceSnippets()
        
        for evidence in seedEvidence {
            modelContext.insert(evidence)
        }
        
        try modelContext.save()
    }
    
    /// Search evidence by tags or content
    func searchEvidence(query: String) -> [EvidenceSnippet] {
        let descriptor = FetchDescriptor<EvidenceSnippet>()
        let allEvidence = (try? modelContext.fetch(descriptor)) ?? []
        
        return allEvidence.filter { snippet in
            snippet.title.localizedCaseInsensitiveContains(query) ||
            snippet.snippet.localizedCaseInsensitiveContains(query) ||
            snippet.tags?.contains { $0.localizedCaseInsensitiveContains(query) } == true
        }
    }
    
    /// Get evidence by source
    func getEvidence(bySource source: EvidenceSource) -> [EvidenceSnippet] {
        let descriptor = FetchDescriptor<EvidenceSnippet>(
            predicate: #Predicate { $0.source == source }
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }
    
    /// Get evidence by method and condition
    func getEvidence(forMethod method: ContraceptiveMethod, condition: String) -> [EvidenceSnippet] {
        let methodTag = method.rawValue
        let descriptor = FetchDescriptor<EvidenceSnippet>()
        let allEvidence = (try? modelContext.fetch(descriptor)) ?? []
        
        return allEvidence.filter { snippet in
            let hasMethodTag = snippet.tags?.contains(methodTag) == true
            let hasConditionTag = snippet.tags?.contains { $0.localizedCaseInsensitiveContains(condition) } == true
            return hasMethodTag && hasConditionTag
        }
    }
    
    // MARK: - Evidence Validation
    
    /// Validate evidence snippet format and content
    private func validateEvidence(_ snippet: EvidenceSnippet) -> Bool {
        // Check required fields
        guard !snippet.title.isEmpty,
              !snippet.snippet.isEmpty,
              snippet.year > 1990,
              snippet.year <= Calendar.current.component(.year, from: Date()) else {
            return false
        }
        
        // Validate URLs if present
        if let urlString = snippet.url,
           let url = URL(string: urlString) {
            let allowedDomains = [
                "who.int", "cdc.gov", "fsrh.org", "rcog.org.uk", 
                "acog.org", "nejm.org", "thelancet.com", "bmj.com"
            ]
            guard allowedDomains.contains(where: { url.host?.contains($0) == true }) else {
                return false
            }
        }
        
        return true
    }
    
    // MARK: - Seed Data
    
    /// Create initial evidence snippets for testing
    private func createSeedEvidenceSnippets() -> [EvidenceSnippet] {
        var snippets: [EvidenceSnippet] = []
        
        // WHO MEC - Migraine with Aura
        let migraineEvidence = EvidenceSnippet(
            title: "Combined hormonal contraceptives and migraine with aura",
            source: .who,
            year: 2024,
            snippet: "Migraine with aura is Category 4 (unacceptable health risk) for combined hormonal contraceptives due to increased risk of ischemic stroke.",
            evidenceLevel: "High"
        )
        migraineEvidence.url = "https://www.who.int/publications/i/item/9789241565400"
        migraineEvidence.tags = ["COC_1stGen", "COC_2ndGen", "COC_3rdGen", "COC_4thGen", "Patch", "Ring", "migraine", "aura", "stroke"]
        snippets.append(migraineEvidence)
        
        // CDC US MEC - Smoking and Age
        let smokingEvidence = EvidenceSnippet(
            title: "Smoking and combined hormonal contraceptives in women ≥35 years",
            source: .cdc,
            year: 2024,
            snippet: "Smoking ≥15 cigarettes per day in women ≥35 years is Category 4 for combined hormonal contraceptives due to cardiovascular risk.",
            evidenceLevel: "High"
        )
        smokingEvidence.url = "https://www.cdc.gov/reproductivehealth/contraception/mmwr/mec/summary.html"
        smokingEvidence.tags = ["COC_1stGen", "COC_2ndGen", "COC_3rdGen", "COC_4thGen", "Patch", "Ring", "smoking", "age", "cardiovascular"]
        snippets.append(smokingEvidence)
        
        // FSRH - Postpartum and CHC
        let postpartumEvidence = EvidenceSnippet(
            title: "Combined hormonal contraceptives in postpartum women",
            source: .fsrh,
            year: 2024,
            snippet: "Combined hormonal contraceptives are Category 4 for the first 21 days postpartum due to increased VTE risk.",
            evidenceLevel: "High"
        )
        postpartumEvidence.url = "https://www.fsrh.org/standards-and-guidance/documents/ceu-clinical-guidance-contraception-after-pregnancy/"
        postpartumEvidence.tags = ["COC_1stGen", "COC_2ndGen", "COC_3rdGen", "COC_4thGen", "Patch", "Ring", "postpartum", "VTE", "thrombosis"]
        snippets.append(postpartumEvidence)
        
        // WHO MEC - IUD and PID
        let iudEvidence = EvidenceSnippet(
            title: "Intrauterine devices and pelvic inflammatory disease",
            source: .who,
            year: 2024,
            snippet: "Current pelvic inflammatory disease is Category 4 for IUD insertion. Past PID with subsequent pregnancy is Category 2.",
            evidenceLevel: "High"
        )
        iudEvidence.url = "https://www.who.int/publications/i/item/9789241565400"
        iudEvidence.tags = ["LNG_IUD", "Cu_IUD", "PID", "infection", "insertion"]
        snippets.append(iudEvidence)
        
        // ACOG - Progestin-only methods
        let progestinEvidence = EvidenceSnippet(
            title: "Progestin-only contraceptives and breastfeeding",
            source: .acog,
            year: 2024,
            snippet: "Progestin-only methods are Category 2 during breastfeeding and do not significantly affect milk production or infant growth.",
            evidenceLevel: "High"
        )
        progestinEvidence.url = "https://www.acog.org/clinical/clinical-guidance/committee-opinion/articles/2017/08/committee-opinion-no-713-immediate-postpartum-long-acting-reversible-contraception"
        progestinEvidence.tags = ["POP", "Implant", "DMPA", "LNG_IUD", "breastfeeding", "lactation"]
        snippets.append(progestinEvidence)
        
        return snippets
    }
}

// MARK: - Evidence Quality Assessment
extension EvidenceAgent {
    
    /// Assess the quality of evidence based on source and level
    func assessEvidenceQuality(_ snippet: EvidenceSnippet) -> EvidenceQuality {
        switch snippet.source {
        case .who, .cdc, .fsrh, .acog:
            return snippet.evidenceLevel == "High" ? .high : .moderate
        case .cochrane:
            return .high
        case .nejm, .lancet, .bmj:
            return snippet.evidenceLevel == "High" ? .high : .moderate
        }
    }
    
    /// Get citation format for evidence
    func formatCitation(_ snippet: EvidenceSnippet) -> Citation {
        return Citation(
            title: snippet.title,
            source: snippet.source.displayName,
            year: snippet.year,
            doi: snippet.doi,
            pmid: snippet.pmid,
            url: snippet.url,
            evidenceLevel: snippet.evidenceLevel
        )
    }
}

// MARK: - Evidence Quality Enum
enum EvidenceQuality: String, CaseIterable {
    case high = "High"
    case moderate = "Moderate"
    case low = "Low"
    
    var displayName: String {
        switch self {
        case .high: return "Alta calidad"
        case .moderate: return "Calidad moderada" 
        case .low: return "Baja calidad"
        }
    }
    
    var color: String {
        switch self {
        case .high: return "#28a745"
        case .moderate: return "#ffc107"
        case .low: return "#dc3545"
        }
    }
}