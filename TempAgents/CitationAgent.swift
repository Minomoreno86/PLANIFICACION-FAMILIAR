//
//  CitationAgent.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import Foundation
import SwiftData

/// Agent responsible for managing medical citations and bibliography
@MainActor
final class CitationAgent: ObservableObject {
    private let evidenceAgent: EvidenceAgent
    private let modelContext: ModelContext
    
    init(evidenceAgent: EvidenceAgent, modelContext: ModelContext) {
        self.evidenceAgent = evidenceAgent
        self.modelContext = modelContext
    }
    
    // MARK: - Citation Management
    
    /// Format multiple citations for display
    func formatCitations(_ citations: [Citation]) -> FormattedCitations {
        let shortCitations = citations.map { $0.shortCitation }
        let fullCitations = citations.map { formatFullCitation($0) }
        
        return FormattedCitations(
            shortFormat: shortCitations.joined(separator: "; "),
            fullFormat: fullCitations,
            count: citations.count
        )
    }
    
    /// Format a single citation in full academic style
    func formatFullCitation(_ citation: Citation) -> String {
        var formatted = ""
        
        // Author/Organization
        formatted += citation.source
        
        // Year
        formatted += " (\(citation.year)). "
        
        // Title
        formatted += citation.title
        
        // Source details
        if citation.source != "WHO" && citation.source != "CDC" {
            formatted += ". \(citation.source)"
        }
        
        // DOI if available
        if let doi = citation.doi, !doi.isEmpty {
            formatted += ". DOI: \(doi)"
        }
        
        // PMID if available
        if let pmid = citation.pmid, !pmid.isEmpty {
            formatted += ". PMID: \(pmid)"
        }
        
        // URL if available and no DOI
        if citation.doi == nil || citation.doi?.isEmpty == true,
           let url = citation.url, !url.isEmpty {
            formatted += ". Available at: \(url)"
        }
        
        return formatted
    }
    
    /// Generate bibliography for a set of recommendations
    func generateBibliography(for recommendations: [DetailedRecommendation]) -> Bibliography {
        var allCitations: [Citation] = []
        var citationsByMethod: [String: [Citation]] = [:]
        
        for recommendation in recommendations {
            let methodName = recommendation.method.displayName
            citationsByMethod[methodName] = recommendation.citations
            allCitations.append(contentsOf: recommendation.citations)
        }
        
        // Remove duplicates based on title and source
        let uniqueCitations = removeDuplicateCitations(allCitations)
        
        // Sort by source priority and year
        let sortedCitations = sortCitationsByPriority(uniqueCitations)
        
        return Bibliography(
            allCitations: sortedCitations,
            citationsByMethod: citationsByMethod,
            totalCount: sortedCitations.count,
            sourceBreakdown: generateSourceBreakdown(sortedCitations)
        )
    }
    
    /// Create citation from evidence snippet
    func createCitation(from snippet: EvidenceSnippet) -> Citation {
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
    
    // MARK: - Citation Validation
    
    /// Validate citation completeness and accuracy
    func validateCitation(_ citation: Citation) -> CitationValidation {
        var issues: [String] = []
        var score = 0
        
        // Check required fields
        if citation.title.isEmpty {
            issues.append("Missing title")
        } else {
            score += 2
        }
        
        if citation.source.isEmpty {
            issues.append("Missing source")
        } else {
            score += 2
        }
        
        if citation.year < 1990 {
            issues.append("Publication year too old")
        } else if citation.year > Calendar.current.component(.year, from: Date()) {
            issues.append("Future publication year")
        } else {
            score += 1
        }
        
        // Check for identifiers
        if citation.doi != nil || citation.pmid != nil {
            score += 2
        }
        
        // Check URL validity
        if let urlString = citation.url,
           let url = URL(string: urlString),
           isValidMedicalSource(url) {
            score += 1
        } else if citation.url != nil {
            issues.append("Invalid or non-medical URL")
        }
        
        let quality: CitationQuality
        if score >= 7 {
            quality = .excellent
        } else if score >= 5 {
            quality = .good
        } else if score >= 3 {
            quality = .adequate
        } else {
            quality = .poor
        }
        
        return CitationValidation(
            isValid: issues.isEmpty,
            quality: quality,
            score: score,
            issues: issues
        )
    }
    
    // MARK: - Source Management
    
    /// Get citations by source type
    func getCitationsBySource(_ source: EvidenceSource) async -> [Citation] {
        let evidenceList = evidenceAgent.getEvidence(bySource: source)
        return evidenceList.map { createCitation(from: $0) }
    }
    
    /// Get recent citations (last 5 years)
    func getRecentCitations() -> [Citation] {
        let currentYear = Calendar.current.component(.year, from: Date())
        let cutoffYear = currentYear - 5
        
        // This would typically fetch from database
        // For now, return empty array as placeholder
        return []
    }
    
    /// Export bibliography in various formats
    func exportBibliography(_ bibliography: Bibliography, format: BibliographyFormat) -> String {
        switch format {
        case .apa:
            return exportAPAFormat(bibliography)
        case .vancouver:
            return exportVancouverFormat(bibliography)
        case .json:
            return exportJSONFormat(bibliography)
        case .plainText:
            return exportPlainTextFormat(bibliography)
        }
    }
    
    // MARK: - Private Helpers
    
    private func removeDuplicateCitations(_ citations: [Citation]) -> [Citation] {
        var seen = Set<String>()
        return citations.filter { citation in
            let key = "\(citation.title)|\(citation.source)|\(citation.year)"
            if seen.contains(key) {
                return false
            } else {
                seen.insert(key)
                return true
            }
        }
    }
    
    private func sortCitationsByPriority(_ citations: [Citation]) -> [Citation] {
        return citations.sorted { first, second in
            let firstPriority = getSourcePriority(first.source)
            let secondPriority = getSourcePriority(second.source)
            
            if firstPriority != secondPriority {
                return firstPriority < secondPriority
            }
            
            return first.year > second.year
        }
    }
    
    private func getSourcePriority(_ source: String) -> Int {
        switch source.lowercased() {
        case "who mec": return 1
        case "us mec (cdc)": return 2
        case "uk mec (fsrh)": return 3
        case "acog": return 4
        case "cochrane reviews": return 5
        case "new england journal of medicine": return 6
        case "the lancet": return 7
        case "british medical journal": return 8
        default: return 9
        }
    }
    
    private func generateSourceBreakdown(_ citations: [Citation]) -> [SourceCount] {
        let grouped = Dictionary(grouping: citations, by: { $0.source })
        return grouped.map { SourceCount(source: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count }
    }
    
    private func isValidMedicalSource(_ url: URL) -> Bool {
        let validDomains = [
            "who.int", "cdc.gov", "fsrh.org", "rcog.org.uk",
            "acog.org", "nejm.org", "thelancet.com", "bmj.com",
            "cochranelibrary.com", "pubmed.ncbi.nlm.nih.gov"
        ]
        
        guard let host = url.host else { return false }
        return validDomains.contains { host.contains($0) }
    }
    
    // MARK: - Export Formats
    
    private func exportAPAFormat(_ bibliography: Bibliography) -> String {
        return bibliography.allCitations.map { citation in
            var apa = "\(citation.source) (\(citation.year)). \(citation.title)"
            if let doi = citation.doi {
                apa += ". https://doi.org/\(doi)"
            }
            return apa
        }.joined(separator: "\n\n")
    }
    
    private func exportVancouverFormat(_ bibliography: Bibliography) -> String {
        return bibliography.allCitations.enumerated().map { index, citation in
            "\(index + 1). \(citation.source). \(citation.title). \(citation.year)."
        }.joined(separator: "\n")
    }
    
    private func exportJSONFormat(_ bibliography: Bibliography) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        
        if let data = try? encoder.encode(bibliography.allCitations),
           let jsonString = String(data: data, encoding: .utf8) {
            return jsonString
        }
        
        return "[]"
    }
    
    private func exportPlainTextFormat(_ bibliography: Bibliography) -> String {
        return bibliography.allCitations.map { citation in
            formatFullCitation(citation)
        }.joined(separator: "\n\n")
    }
}

// MARK: - Supporting Structures

struct FormattedCitations {
    let shortFormat: String
    let fullFormat: [String]
    let count: Int
    
    var displayText: String {
        return count == 1 ? "1 referencia" : "\(count) referencias"
    }
}

struct Bibliography {
    let allCitations: [Citation]
    let citationsByMethod: [String: [Citation]]
    let totalCount: Int
    let sourceBreakdown: [SourceCount]
}

struct SourceCount {
    let source: String
    let count: Int
}

struct CitationValidation {
    let isValid: Bool
    let quality: CitationQuality
    let score: Int
    let issues: [String]
}

enum CitationQuality: String, CaseIterable {
    case excellent = "excellent"
    case good = "good"
    case adequate = "adequate"
    case poor = "poor"
    
    var displayName: String {
        switch self {
        case .excellent: return "Excelente"
        case .good: return "Buena"
        case .adequate: return "Adecuada"
        case .poor: return "Deficiente"
        }
    }
    
    var color: String {
        switch self {
        case .excellent: return "#28a745"
        case .good: return "#17a2b8"
        case .adequate: return "#ffc107"
        case .poor: return "#dc3545"
        }
    }
}

enum BibliographyFormat: String, CaseIterable {
    case apa = "apa"
    case vancouver = "vancouver"
    case json = "json"
    case plainText = "plain"
    
    var displayName: String {
        switch self {
        case .apa: return "APA Style"
        case .vancouver: return "Vancouver Style"
        case .json: return "JSON Format"
        case .plainText: return "Plain Text"
        }
    }
}