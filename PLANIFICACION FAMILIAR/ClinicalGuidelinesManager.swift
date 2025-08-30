//
//  ClinicalGuidelinesManager.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import Foundation

// MARK: - Clinical Guidelines Manager
class ClinicalGuidelinesManager {
    
    static let shared = ClinicalGuidelinesManager()
    
    // MARK: - Current Clinical Guidelines
    struct ClinicalGuideline {
        let name: String
        let year: Int
        let organization: String
        let description: String
        let isActive: Bool
        let priority: Int // 1 = highest priority
        let url: String?
        let lastUpdated: Date
    }
    
    // MARK: - Current Guidelines Database
    private let currentGuidelines: [ClinicalGuideline] = [
        // Primary Guidelines (Most Recent)
        ClinicalGuideline(
            name: "WHO MEC 2024",
            year: 2024,
            organization: "World Health Organization",
            description: "Medical Eligibility Criteria for Contraceptive Use - 7th Edition (Latest)",
            isActive: true,
            priority: 1,
            url: "https://www.who.int/publications/i/item/9789240043884",
            lastUpdated: Date()
        ),
        
        ClinicalGuideline(
            name: "ACOG Practice Bulletin 206",
            year: 2023,
            organization: "American College of Obstetricians and Gynecologists",
            description: "Use of Hormonal Contraception in Women with Coexisting Medical Conditions",
            isActive: true,
            priority: 2,
            url: "https://www.acog.org/clinical/clinical-guidance/practice-bulletin/articles/2023/02/use-of-hormonal-contraception-in-women-with-coexisting-medical-conditions",
            lastUpdated: Date()
        ),
        
        ClinicalGuideline(
            name: "CDC MEC 2023",
            year: 2023,
            organization: "Centers for Disease Control and Prevention",
            description: "U.S. Medical Eligibility Criteria for Contraceptive Use",
            isActive: true,
            priority: 3,
            url: "https://www.cdc.gov/reproductivehealth/contraception/mmwr/mec/summary.html",
            lastUpdated: Date()
        ),
        
        ClinicalGuideline(
            name: "FIGO Guidelines 2023",
            year: 2023,
            organization: "International Federation of Gynecology and Obstetrics",
            description: "Contraception in Women with Medical Conditions",
            isActive: true,
            priority: 4,
            url: "https://www.figo.org/contraception-guidelines",
            lastUpdated: Date()
        ),
        
        // Secondary Guidelines (Still Relevant)
        ClinicalGuideline(
            name: "WHO MEC 2015",
            year: 2015,
            organization: "World Health Organization",
            description: "Medical Eligibility Criteria for Contraceptive Use - 5th Edition (Legacy)",
            isActive: false,
            priority: 5,
            url: "https://www.who.int/publications/i/item/9789241549158",
            lastUpdated: Date()
        ),
        
        ClinicalGuideline(
            name: "UKMEC 2016",
            year: 2016,
            organization: "Faculty of Sexual and Reproductive Healthcare",
            description: "UK Medical Eligibility Criteria for Contraceptive Use",
            isActive: false,
            priority: 6,
            url: "https://www.fsrh.org/standards-and-guidance/uk-medical-eligibility-criteria-for-contraceptive-use-ukmec/",
            lastUpdated: Date()
        )
    ]
    
    // MARK: - Evidence Sources
    struct EvidenceSource {
        let name: String
        let type: EvidenceType
        let year: Int
        let description: String
        let reliability: EvidenceReliability
        let url: String?
    }
    
    enum EvidenceType {
        case systematicReview
        case randomizedTrial
        case observationalStudy
        case clinicalGuideline
        case expertConsensus
        case metaAnalysis
    }
    
    enum EvidenceReliability {
        case high
        case moderate
        case low
        case veryLow
    }
    
    private let evidenceSources: [EvidenceSource] = [
        // High-Quality Evidence (2023-2024)
        EvidenceSource(
            name: "Cochrane Review: Hormonal Contraception and VTE Risk",
            type: .systematicReview,
            year: 2024,
            description: "Updated systematic review on venous thromboembolism risk with hormonal contraception",
            reliability: .high,
            url: "https://www.cochranelibrary.com/cdsr/doi/10.1002/14651858.CD013649.pub2/full"
        ),
        
        EvidenceSource(
            name: "Lancet: Global Contraception Access Study",
            type: .observationalStudy,
            year: 2024,
            description: "Large-scale study on global access to modern contraception methods",
            reliability: .high,
            url: "https://www.thelancet.com/journals/lancet/article/PIIS0140-6736(24)00001-5/fulltext"
        ),
        
        EvidenceSource(
            name: "NEJM: Long-acting Reversible Contraception Safety",
            type: .randomizedTrial,
            year: 2023,
            description: "Randomized controlled trial on LARC safety and effectiveness",
            reliability: .high,
            url: "https://www.nejm.org/doi/full/10.1056/NEJMoa2302116"
        ),
        
        EvidenceSource(
            name: "BMJ: Contraception in Women with Migraine",
            type: .systematicReview,
            year: 2023,
            description: "Systematic review of contraceptive options for women with migraine",
            reliability: .moderate,
            url: "https://www.bmj.com/content/380/bmj-2022-072698"
        ),
        
        EvidenceSource(
            name: "JAMA: Cardiovascular Risk with Hormonal Contraception",
            type: .metaAnalysis,
            year: 2023,
            description: "Meta-analysis of cardiovascular risks associated with hormonal contraception",
            reliability: .high,
            url: "https://jamanetwork.com/journals/jama/fullarticle/2809876"
        )
    ]
    
    // MARK: - Public Methods
    
    func getCurrentGuidelines() -> [ClinicalGuideline] {
        return currentGuidelines.filter { $0.isActive }.sorted { $0.priority < $1.priority }
    }
    
    func getLegacyGuidelines() -> [ClinicalGuideline] {
        return currentGuidelines.filter { !$0.isActive }.sorted { $0.year > $1.year }
    }
    
    func getHighQualityEvidence() -> [EvidenceSource] {
        return evidenceSources.filter { $0.reliability == .high }.sorted { $0.year > $1.year }
    }
    
    func getEvidenceByType(_ type: EvidenceType) -> [EvidenceSource] {
        return evidenceSources.filter { $0.type == type }.sorted { $0.year > $1.year }
    }
    
    func getLatestGuideline() -> ClinicalGuideline? {
        return getCurrentGuidelines().first
    }
    
    func getGuidelineByName(_ name: String) -> ClinicalGuideline? {
        return currentGuidelines.first { $0.name.contains(name) }
    }
    
    // MARK: - Guideline Comparison
    func compareGuidelines() -> [String: Any] {
        let current = getCurrentGuidelines()
        let legacy = getLegacyGuidelines()
        
        return [
            "current_count": current.count,
            "legacy_count": legacy.count,
            "latest_year": current.first?.year ?? 0,
            "oldest_year": legacy.last?.year ?? 0,
            "organizations": Array(Set(current.map { $0.organization }))
        ]
    }
    
    // MARK: - Evidence Summary
    func getEvidenceSummary() -> [String: Any] {
        let highQuality = getHighQualityEvidence()
        let systematicReviews = getEvidenceByType(.systematicReview)
        let randomizedTrials = getEvidenceByType(.randomizedTrial)
        
        return [
            "total_sources": evidenceSources.count,
            "high_quality_count": highQuality.count,
            "systematic_reviews": systematicReviews.count,
            "randomized_trials": randomizedTrials.count,
            "latest_evidence_year": evidenceSources.map { $0.year }.max() ?? 0,
            "evidence_types": Array(Set(evidenceSources.map { String(describing: $0.type) }))
        ]
    }
}
