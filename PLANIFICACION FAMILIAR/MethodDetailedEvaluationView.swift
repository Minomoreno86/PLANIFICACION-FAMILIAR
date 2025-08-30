//
//  MethodDetailedEvaluationView.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//  Based on WHO Medical Eligibility Criteria for Contraceptive Use, 5th Edition 2015
//

import SwiftUI

struct MethodDetailedEvaluationView: View {
    let method: ContraceptiveMethod
    let result: MECDecisionResult
    let profile: PatientProfile
    
    @Environment(\.dismiss) private var dismiss
    @State private var selectedSection = 0
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    // Method Header
                    MethodHeaderCard(method: method, result: result)
                    
                    // MEC Evaluation Summary
                    MECEvaluationSummaryCard(result: result)
                    
                    // Detailed Analysis Sections
                    TabView(selection: $selectedSection) {
                        
                        // Clinical Considerations
                        ClinicalConsiderationsSection(result: result)
                            .tag(0)
                        
                        // Evidence & Citations
                        EvidenceCitationsSection(citations: result.citations)
                            .tag(1)
                        
                        // Patient-Specific Counseling
                        PersonalizedCounselingSection(method: method, profile: profile, result: result)
                            .tag(2)
                        
                        // Follow-up Requirements
                        FollowUpRequirementsSection(method: method, result: result)
                            .tag(3)
                    }
                    .tabViewStyle(PageTabViewStyle())
                    .frame(height: 400)
                    
                    // Section Navigation
                    HStack {
                        TabButton(title: "Clínico", isSelected: selectedSection == 0) {
                            selectedSection = 0
                        }
                        TabButton(title: "Evidencia", isSelected: selectedSection == 1) {
                            selectedSection = 1
                        }
                        TabButton(title: "Consejería", isSelected: selectedSection == 2) {
                            selectedSection = 2
                        }
                        TabButton(title: "Seguimiento", isSelected: selectedSection == 3) {
                            selectedSection = 3
                        }
                    }
                }
                .padding()
            }
            .navigationTitle(method.displayName)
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

// MARK: - Method Header Card
struct MethodHeaderCard: View {
    let method: ContraceptiveMethod
    let result: MECDecisionResult
    
    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading) {
                        Text(method.displayName)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text(method.category.displayName)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    MECCategoryBadge(category: result.mec)
                }
                
                // Method Characteristics
                VStack(alignment: .leading, spacing: 4) {
                    Text("Características del método:")
                        .font(.caption)
                        .fontWeight(.semibold)
                    
                    HStack {
                        MethodCharacteristicTag(text: "Eficacia: \(method.efficacy)", color: .green)
                        MethodCharacteristicTag(text: method.containsEstrogen ? "Con estrógeno" : "Sin estrógeno", 
                                              color: method.containsEstrogen ? .orange : .blue)
                    }
                    
                    HStack {
                        MethodCharacteristicTag(text: "Duración: \(method.duration)", color: .purple)
                        MethodCharacteristicTag(text: method.isReversible ? "Reversible" : "Permanente", 
                                              color: method.isReversible ? .green : .red)
                    }
                }
            }
        }
    }
}

// MARK: - MEC Evaluation Summary Card
struct MECEvaluationSummaryCard: View {
    let result: MECDecisionResult
    
    var body: some View {
        GroupBox("Evaluación WHO MEC Detallada") {
            VStack(alignment: .leading, spacing: 12) {
                
                // MEC Category with Description
                HStack {
                    MECCategoryBadge(category: result.mec)
                    
                    VStack(alignment: .leading) {
                        Text(result.mec.displayName)
                            .font(.headline)
                            .fontWeight(.semibold)
                        Text(result.mec.description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Divider()
                
                // Clinical Assessment
                if !result.contraindications.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("❌ CONTRAINDICACIONES (\(result.contraindications.count))")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.red)
                        
                        ForEach(Array(result.contraindications.enumerated()), id: \.offset) { index, condition in
                            Text("• \(condition)")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                }
                
                if !result.precautions.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("⚠️ PRECAUCIONES (\(result.precautions.count))")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.orange)
                        
                        ForEach(result.precautions, id: \.self) { condition in
                            Text("• \(condition)")
                                .font(.caption)
                                .foregroundColor(.orange)
                        }
                    }
                }
                
                if !result.supportingConditions.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("✅ CONDICIONES FAVORABLES (\(result.supportingConditions.count))")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.green)
                        
                        ForEach(result.supportingConditions, id: \.self) { condition in
                            Text("• \(condition)")
                                .font(.caption)
                                .foregroundColor(.green)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Clinical Considerations Section
struct ClinicalConsiderationsSection: View {
    let result: MECDecisionResult
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Consideraciones Clínicas")
                .font(.title2)
                .fontWeight(.semibold)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    
                    // WHO MEC Reasoning
                    if !result.reasons.isEmpty {
                        GroupBox("Razonamiento WHO MEC") {
                            VStack(alignment: .leading, spacing: 6) {
                                ForEach(result.reasons, id: \.self) { reason in
                                    Text(reason)
                                        .font(.body)
                                }
                            }
                        }
                    }
                    
                    // Clinical Decision Framework
                    GroupBox("Marco de Decisión Clínica") {
                        VStack(alignment: .leading, spacing: 8) {
                            switch result.mec {
                            case .category1:
                                ClinicalFrameworkContent(
                                    title: "Sin restricciones de uso",
                                    points: [
                                        "Método puede ser usado sin restricciones",
                                        "No se requieren evaluaciones médicas adicionales",
                                        "Seguimiento de rutina estándar",
                                        "Educación sobre uso correcto del método"
                                    ],
                                    color: .green
                                )
                                
                            case .category2:
                                ClinicalFrameworkContent(
                                    title: "Ventajas generalmente superan riesgos",
                                    points: [
                                        "Método generalmente puede ser usado",
                                        "Seguimiento cuidadoso puede ser requerido",
                                        "Considerar condiciones médicas específicas",
                                        "Educación sobre signos de alarma"
                                    ],
                                    color: .blue
                                )
                                
                            case .category3:
                                ClinicalFrameworkContent(
                                    title: "Riesgos generalmente superan ventajas",
                                    points: [
                                        "Método generalmente no recomendado",
                                        "Requiere juicio clínico experto",
                                        "Considerar métodos alternativos primero",
                                        "Si se usa: seguimiento médico frecuente"
                                    ],
                                    color: .orange
                                )
                                
                            case .category4:
                                ClinicalFrameworkContent(
                                    title: "Riesgo inaceptable para la salud",
                                    points: [
                                        "Método no debe ser usado",
                                        "Contraindicación médica absoluta",
                                        "Buscar métodos alternativos seguros",
                                        "Referir para evaluación especializada si necesario"
                                    ],
                                    color: .red
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Evidence Citations Section
struct EvidenceCitationsSection: View {
    let citations: [Citation]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Evidencia Científica")
                .font(.title2)
                .fontWeight(.semibold)
            
            if citations.isEmpty {
                EmptyStateView(
                    icon: "doc.text",
                    title: "Sin citas específicas",
                    message: "Se aplican las guías generales WHO MEC 2015"
                )
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(citations, id: \.title) { citation in
                            CitationCard(citation: citation)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Personalized Counseling Section
struct PersonalizedCounselingSection: View {
    let method: ContraceptiveMethod
    let profile: PatientProfile
    let result: MECDecisionResult
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Consejería Personalizada")
                .font(.title2)
                .fontWeight(.semibold)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    
                    // Method-specific counseling
                    GroupBox("Consejería del Método") {
                        VStack(alignment: .leading, spacing: 6) {
                            let counselingPoints = getPersonalizedCounselingPoints()
                            ForEach(counselingPoints, id: \.self) { point in
                                Text(point)
                                    .font(.body)
                            }
                        }
                    }
                    
                    // Risk factors counseling
                    if !result.contraindications.isEmpty || !result.precautions.isEmpty {
                        GroupBox("Factores de Riesgo") {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Discutir con la paciente:")
                                    .fontWeight(.semibold)
                                
                                ForEach(getRiskCounselingPoints(), id: \.self) { point in
                                    Text(point)
                                        .font(.body)
                                }
                            }
                        }
                    }
                    
                    // Follow-up counseling
                    GroupBox("Instrucciones de Seguimiento") {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(getFollowUpInstructions(), id: \.self) { instruction in
                                Text(instruction)
                                    .font(.body)
                            }
                        }
                    }
                }
            }
        }
    }
    
    private func getPersonalizedCounselingPoints() -> [String] {
        var points: [String] = []
        
        switch method {
        case .cuIUD:
            points.append("• Inserción por profesional capacitado")
            points.append("• Eficacia inmediata tras inserción")
            points.append("• Posible aumento en flujo menstrual")
            points.append("• Revisión de hilos mensual")
            
        case .coc_2ndGen, .coc_3rdGen:
            points.append("• Tomar diariamente a la misma hora")
            points.append("• Qué hacer si olvida una píldora")
            points.append("• Interacciones con otros medicamentos")
            points.append("• Beneficios no anticonceptivos")
            
        case .implant:
            points.append("• Inserción subdérmica en brazo")
            points.append("• Eficacia por 3 años")
            points.append("• Cambios en patrón menstrual normales")
            points.append("• Posibilidad de remoción en cualquier momento")
            
        default:
            points.append("• Información específica del método")
            points.append("• Uso correcto y consistente")
            points.append("• Eficacia y limitaciones")
        }
        
        return points
    }
    
    private func getRiskCounselingPoints() -> [String] {
        var points: [String] = []
        
        if profile.smoker {
            points.append("• Cesación tabáquica reduce significativamente riesgos")
        }
        
        if profile.hypertensionUncontrolled {
            points.append("• Control de presión arterial es prioritario")
        }
        
        if let bmi = profile.calculatedBMI, bmi >= 30 {
            points.append("• Pérdida de peso mejora eficacia y reduce riesgos")
        }
        
        if profile.migraineWithAura {
            points.append("• Monitoreo de síntomas neurológicos")
        }
        
        return points
    }
    
    private func getFollowUpInstructions() -> [String] {
        var instructions: [String] = []
        
        switch result.mec {
        case .category1:
            instructions.append("• Seguimiento de rutina según protocolo estándar")
            instructions.append("• Consulta ante dudas o efectos adversos")
            
        case .category2:
            instructions.append("• Seguimiento a los 1-3 meses del inicio")
            instructions.append("• Monitoreo de condiciones médicas existentes")
            
        case .category3:
            instructions.append("• Seguimiento médico frecuente requerido")
            instructions.append("• Evaluación riesgo-beneficio regular")
            
        case .category4:
            instructions.append("• No usar este método")
            instructions.append("• Explorar alternativas seguras")
        }
        
        return instructions
    }
}

// MARK: - Follow-up Requirements Section
struct FollowUpRequirementsSection: View {
    let method: ContraceptiveMethod
    let result: MECDecisionResult
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Requerimientos de Seguimiento")
                .font(.title2)
                .fontWeight(.semibold)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    
                    // Initial follow-up
                    GroupBox("Seguimiento Inicial") {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Primera consulta de seguimiento:")
                                .fontWeight(.semibold)
                            
                            switch result.mec {
                            case .category1:
                                Text("• 3-6 meses después del inicio")
                                Text("• Evaluación de satisfacción y efectos adversos")
                                
                            case .category2:
                                Text("• 1-3 meses después del inicio")
                                Text("• Monitoreo de condiciones de precaución")
                                
                            case .category3:
                                Text("• 1 mes después del inicio")
                                Text("• Evaluación médica especializada")
                                
                            case .category4:
                                Text("• NO APLICABLE - Método contraindicado")
                                    .foregroundColor(.red)
                            }
                        }
                    }
                    
                    // Routine follow-up
                    GroupBox("Seguimiento de Rutina") {
                        VStack(alignment: .leading, spacing: 6) {
                            let routineSchedule = getRoutineFollowUpSchedule()
                            ForEach(routineSchedule, id: \.self) { item in
                                Text(item)
                                    .font(.body)
                            }
                        }
                    }
                    
                    // Warning signs
                    GroupBox("Signos de Alarma para Consulta Inmediata") {
                        VStack(alignment: .leading, spacing: 6) {
                            let warningSigns = getMethodSpecificWarningSigns()
                            ForEach(warningSigns, id: \.self) { sign in
                                Text(sign)
                                    .font(.body)
                                    .foregroundColor(.red)
                            }
                        }
                    }
                }
            }
        }
    }
    
    private func getRoutineFollowUpSchedule() -> [String] {
        var schedule: [String] = []
        
        switch method {
        case .cuIUD:
            schedule.append("• 3-6 semanas post-inserción")
            schedule.append("• Anualmente para revisión general")
            schedule.append("• Cada 5-10 años según tipo de DIU")
            
        case .coc_2ndGen, .coc_3rdGen, .coc_4thGen:
            schedule.append("• Cada 6 meses el primer año")
            schedule.append("• Anualmente si no hay complicaciones")
            schedule.append("• Control de presión arterial regular")
            
        case .implant:
            schedule.append("• 3 meses post-inserción")
            schedule.append("• Anualmente durante 3 años")
            schedule.append("• Antes del vencimiento para remoción/reemplazo")
            
        default:
            schedule.append("• Según protocolo específico del método")
            schedule.append("• Evaluación anual mínima")
        }
        
        return schedule
    }
    
    private func getMethodSpecificWarningSigns() -> [String] {
        var signs: [String] = []
        
        if method.containsEstrogen {
            signs.append("• Dolor torácico intenso o disnea")
            signs.append("• Cefalea intensa nueva o persistente")
            signs.append("• Alteraciones visuales")
            signs.append("• Dolor en piernas con hinchazón")
        }
        
        switch method {
        case .cuIUD:
            signs.append("• Dolor pélvico severo")
            signs.append("• Sangrado abundante prolongado")
            signs.append("• Fiebre o escalofríos")
            signs.append("• No palpar hilos del DIU")
            
        case .implant:
            signs.append("• Dolor o infección en sitio de inserción")
            signs.append("• Sangrado abundante prolongado")
            
        default:
            signs.append("• Efectos adversos severos")
            signs.append("• Síntomas inusuales persistentes")
        }
        
        return signs
    }
}

// MARK: - Supporting Components
struct MECCategoryBadge: View {
    let category: MECCategory
    
    var body: some View {
        Text("MEC \(category.rawValue)")
            .font(.headline)
            .fontWeight(.bold)
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(category.color)
            .cornerRadius(8)
    }
}

struct MethodCharacteristicTag: View {
    let text: String
    let color: Color
    
    var body: some View {
        Text(text)
            .font(.caption2)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.2))
            .foregroundColor(color)
            .cornerRadius(6)
    }
}

struct ClinicalFrameworkContent: View {
    let title: String
    let points: [String]
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(color)
            
            ForEach(points, id: \.self) { point in
                Text("• \(point)")
                    .font(.body)
            }
        }
    }
}

struct CitationCard: View {
    let citation: Citation
    
    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 6) {
                Text(citation.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text("\(citation.authors) (\(citation.year))")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                if !citation.journal.isEmpty {
                    Text(citation.journal)
                        .font(.caption)
                        .foregroundColor(.blue)
                }
                
                HStack {
                    Text("Nivel de evidencia: \(citation.evidenceLevel.displayName)")
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(citation.evidenceLevel.color.opacity(0.2))
                        .cornerRadius(4)
                    
                    Spacer()
                    
                    Text(citation.source.displayName)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
}

// MARK: - Extensions
extension MECCategory {
    var color: Color {
        switch self {
        case .category1: return .green
        case .category2: return .blue
        case .category3: return .orange
        case .category4: return .red
        }
    }
    
    var description: String {
        switch self {
        case .category1: return "Sin restricciones médicas para el uso del método"
        case .category2: return "Ventajas del uso generalmente superan los riesgos teóricos o comprobados"
        case .category3: return "Riesgos teóricos o comprobados generalmente superan las ventajas"
        case .category4: return "Condición que representa un riesgo de salud inaceptable"
        }
    }
}

extension EvidenceLevel {
    var displayName: String {
        switch self {
        case .high: return "Alto"
        case .moderate: return "Moderado"
        case .low: return "Bajo"
        case .veryLow: return "Muy bajo"
        }
    }
    
    var color: Color {
        switch self {
        case .high: return .green
        case .moderate: return .blue
        case .low: return .orange
        case .veryLow: return .red
        }
    }
}

extension CitationSource {
    var displayName: String {
        switch self {
        case .who: return "WHO"
        case .cdc: return "CDC"
        case .fsrh: return "FSRH"
        case .nejm: return "NEJM"
        case .bmj: return "BMJ"
        case .cochrane: return "Cochrane"
        case .other: return "Otro"
        }
    }
}

#Preview {
    let sampleResult = MECDecisionResult(
        method: ContraceptiveMethod.cuIUD,
        mec: MECCategory.category1,
        reasons: ["✅ RECOMENDADO: Método sin restricciones médicas"],
        citations: [],
        contraindications: [],
        precautions: [],
        supportingConditions: []
    )
    
    let sampleProfile = PatientProfile(age: 25)
    
    MethodDetailedEvaluationView(
        method: .cuIUD,
        result: sampleResult,
        profile: sampleProfile
    )
}