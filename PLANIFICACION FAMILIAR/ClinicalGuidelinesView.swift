//
//  ClinicalGuidelinesView.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import SwiftUI

struct ClinicalGuidelinesView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab = 0
    
    private let guidelinesManager = ClinicalGuidelinesManager.shared
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Guías Clínicas Actualizadas")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Evidencia médica más reciente para planificación familiar")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    // Current Guidelines Summary
                    GroupBox("Guías Principales (2023-2024)") {
                        VStack(spacing: 12) {
                            ForEach(guidelinesManager.getCurrentGuidelines(), id: \.name) { guideline in
                                CurrentGuidelineCard(guideline: guideline)
                            }
                        }
                    }
                    
                    // Evidence Quality Summary
                    GroupBox("Calidad de Evidencia") {
                        let summary = guidelinesManager.getEvidenceSummary()
                        VStack(spacing: 12) {
                            HStack {
                                Text("Fuentes de evidencia:")
                                    .fontWeight(.medium)
                                Spacer()
                                Text("\(summary["total_sources"] as? Int ?? 0)")
                                    .fontWeight(.bold)
                                    .foregroundColor(.blue)
                            }
                            
                            HStack {
                                Text("Evidencia de alta calidad:")
                                    .fontWeight(.medium)
                                Spacer()
                                Text("\(summary["high_quality_count"] as? Int ?? 0)")
                                    .fontWeight(.bold)
                                    .foregroundColor(.green)
                            }
                            
                            HStack {
                                Text("Revisiones sistemáticas:")
                                    .fontWeight(.medium)
                                Spacer()
                                Text("\(summary["systematic_reviews"] as? Int ?? 0)")
                                    .fontWeight(.bold)
                                    .foregroundColor(.orange)
                            }
                            
                            HStack {
                                Text("Año más reciente:")
                                    .fontWeight(.medium)
                                Spacer()
                                Text("\(summary["latest_evidence_year"] as? Int ?? 0)")
                                    .fontWeight(.bold)
                                    .foregroundColor(.purple)
                            }
                        }
                    }
                    
                    // High Quality Evidence
                    GroupBox("Evidencia de Alta Calidad (2023-2024)") {
                        VStack(spacing: 12) {
                            ForEach(guidelinesManager.getHighQualityEvidence(), id: \.name) { evidence in
                                EvidenceSourceCard(evidence: evidence)
                            }
                        }
                    }
                    
                    // Legacy Guidelines
                    GroupBox("Guías Históricas (Para Referencia)") {
                        VStack(spacing: 12) {
                            ForEach(guidelinesManager.getLegacyGuidelines(), id: \.name) { guideline in
                                LegacyGuidelineCard(guideline: guideline)
                            }
                        }
                    }
                    
                    // Update Notice
                    GroupBox("Nota de Actualización") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("🔄 Sistema Actualizado")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .foregroundColor(.green)
                            
                            Text("Gynevia ahora utiliza las guías clínicas más recientes disponibles:")
                                .font(.body)
                            
                            Text("• WHO MEC 2024 (7ª Edición)")
                            Text("• ACOG Practice Bulletin 206 (2023)")
                            Text("• CDC MEC 2023")
                            Text("• FIGO Guidelines 2023")
                            
                            Text("Esto asegura que las evaluaciones MEC estén basadas en la evidencia médica más actualizada disponible.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.top, 4)
                        }
                        .padding()
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(8)
                    }
                }
                .padding()
            }
            .navigationTitle("Guías Clínicas")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct CurrentGuidelineCard: View {
    let guideline: ClinicalGuidelinesManager.ClinicalGuideline
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(guideline.name)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("\(guideline.year)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.green.opacity(0.2))
                    .foregroundColor(.green)
                    .cornerRadius(4)
            }
            
            Text(guideline.organization)
                .font(.subheadline)
                .foregroundColor(.blue)
            
            Text(guideline.description)
                .font(.body)
                .foregroundColor(.secondary)
            
            HStack {
                Text("Prioridad:")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("\(guideline.priority)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.orange)
                
                Spacer()
                
                if let url = guideline.url {
                    Link("Ver fuente", destination: URL(string: url)!)
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
        }
        .padding()
        .background(Color.green.opacity(0.05))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.green.opacity(0.3), lineWidth: 1)
        )
    }
}

struct EvidenceSourceCard: View {
    let evidence: ClinicalGuidelinesManager.EvidenceSource
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(evidence.name)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("\(evidence.year)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(reliabilityColor.opacity(0.2))
                    .foregroundColor(reliabilityColor)
                    .cornerRadius(4)
            }
            
            Text(evidence.description)
                .font(.body)
                .foregroundColor(.secondary)
            
            HStack {
                Text(evidence.type.description)
                    .font(.caption)
                    .fontWeight(.medium)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.blue.opacity(0.1))
                    .foregroundColor(.blue)
                    .cornerRadius(4)
                
                Spacer()
                
                if let url = evidence.url {
                    Link("Ver estudio", destination: URL(string: url)!)
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
        }
        .padding()
        .background(reliabilityColor.opacity(0.05))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(reliabilityColor.opacity(0.3), lineWidth: 1)
        )
    }
    
    private var reliabilityColor: Color {
        switch evidence.reliability {
        case .high: return .green
        case .moderate: return .orange
        case .low: return .red
        case .veryLow: return .gray
        }
    }
}

struct LegacyGuidelineCard: View {
    let guideline: ClinicalGuidelinesManager.ClinicalGuideline
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(guideline.name)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("\(guideline.year)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.gray.opacity(0.2))
                    .foregroundColor(.gray)
                    .cornerRadius(4)
            }
            
            Text(guideline.organization)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Text(guideline.description)
                .font(.body)
                .foregroundColor(.secondary)
            
            Text("⚠️ Guía histórica - Para referencia únicamente")
                .font(.caption)
                .foregroundColor(.orange)
                .fontWeight(.medium)
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Extensions
extension ClinicalGuidelinesManager.EvidenceType {
    var description: String {
        switch self {
        case .systematicReview: return "Revisión Sistemática"
        case .randomizedTrial: return "Ensayo Aleatorizado"
        case .observationalStudy: return "Estudio Observacional"
        case .clinicalGuideline: return "Guía Clínica"
        case .expertConsensus: return "Consenso de Expertos"
        case .metaAnalysis: return "Meta-análisis"
        }
    }
}

#Preview {
    ClinicalGuidelinesView()
}
