//
//  MedicalEvaluationView.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import SwiftUI
import SwiftData

struct EnhancedMedicalEvaluationView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var patientAge: String = ""
    @State private var isSmoker = false
    @State private var hasMigraineAura = false
    @State private var hasHypertension = false
    @State private var hasDiabetes = false
    @State private var hasVTEHistory = false
    @State private var isPostpartum = false
    @State private var postpartumDays: String = ""
    @State private var isBreastfeeding = false
    @State private var hasLiverDisease = false
    @State private var hasCancer = false
    
    @State private var showingResults = false
    @State private var evaluationResults: String = ""
    @State private var isEvaluating = false
    @State private var showingDisclaimer = true
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Medical Disclaimer Alert
                    if showingDisclaimer {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(.orange)
                                Text("AVISO MÉDICO IMPORTANTE")
                                    .font(.headline)
                                    .fontWeight(.bold)
                                Spacer()
                                Button("✕") {
                                    showingDisclaimer = false
                                }
                            }
                            
                            Text("Esta herramienta está basada en los Criterios Médicos de Elegibilidad (MEC) de la OMS y es SOLO para apoyo clínico. NO reemplaza:")
                                .font(.body)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("• El juicio clínico profesional")
                                Text("• La evaluación médica completa")
                                Text("• La historia clínica detallada")
                                Text("• El examen físico")
                            }
                            .font(.body)
                            
                            Text("SIEMPRE consulte con un profesional de salud calificado.")
                                .font(.body)
                                .fontWeight(.semibold)
                                .foregroundColor(.red)
                        }
                        .padding()
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                        )
                    }
                    
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Evaluación MEC (Criterios Médicos de Elegibilidad)")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Basado en WHO MEC 2015, CDC US MEC 2016, ACOG Guidelines")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    // Basic Information
                    GroupBox("Información Básica") {
                        VStack(alignment: .leading, spacing: 15) {
                            HStack {
                                Text("Edad:")
                                    .fontWeight(.medium)
                                TextField("Años", text: $patientAge)
                                    .textFieldStyle(.roundedBorder)
                                    #if os(iOS)
                                    .keyboardType(.numberPad)
                                    #endif
                            }
                        }
                    }
                    
                    // Risk Factors
                    GroupBox("Factores de Riesgo Cardiovascular") {
                        VStack(alignment: .leading, spacing: 12) {
                            Toggle("Fumadora (≥15 cigarrillos/día)", isOn: $isSmoker)
                            Toggle("Migraña con aura", isOn: $hasMigraineAura)
                            Toggle("Hipertensión no controlada (≥160/100)", isOn: $hasHypertension)
                            Toggle("Diabetes con complicaciones vasculares", isOn: $hasDiabetes)
                            Toggle("Historia de tromboembolismo venoso", isOn: $hasVTEHistory)
                        }
                    }
                    
                    // Reproductive History
                    GroupBox("Historia Reproductiva") {
                        VStack(alignment: .leading, spacing: 12) {
                            Toggle("Postparto", isOn: $isPostpartum)
                            
                            if isPostpartum {
                                HStack {
                                    Text("Días postparto:")
                                        .fontWeight(.medium)
                                    TextField("Días", text: $postpartumDays)
                                        .textFieldStyle(.roundedBorder)
                                        #if os(iOS)
                                        .keyboardType(.numberPad)
                                        #endif
                                }
                            }
                            
                            Toggle("Lactancia materna activa", isOn: $isBreastfeeding)
                        }
                    }
                    
                    // Other Conditions
                    GroupBox("Otras Condiciones Médicas") {
                        VStack(alignment: .leading, spacing: 12) {
                            Toggle("Enfermedad hepática activa", isOn: $hasLiverDisease)
                            Toggle("Cáncer hormono-dependiente actual", isOn: $hasCancer)
                        }
                    }
                    
                    // Evaluate Button
                    Button(action: performEvaluation) {
                        HStack {
                            if isEvaluating {
                                ProgressView()
                                    .scaleEffect(0.8)
                            }
                            Text(isEvaluating ? "Evaluando criterios MEC..." : "Generar Evaluación MEC con Referencias")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.pink)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .disabled(patientAge.isEmpty || isEvaluating)
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Evaluación MEC")
            .sheet(isPresented: $showingResults) {
                EnhancedMedicalResultsView(results: evaluationResults)
            }
        }
    }
    
    private func performEvaluation() {
        guard let age = Int(patientAge), age > 0 else { return }
        
        isEvaluating = true
        
        // Enhanced MEC evaluation with proper citations
        var contraindications: [String] = []
        var precautions: [String] = []
        var recommendations: [String] = []
        var citations: [String] = []
        
        // Medical Disclaimer
        let disclaimer = """
        ⚠️ DISCLAIMER MÉDICO:
        Esta evaluación está basada en los Criterios Médicos de Elegibilidad (MEC) de la OMS 2015 y las guías del CDC 2016.
        Es una herramienta de APOYO CLÍNICO únicamente. NO sustituye el criterio médico profesional.
        
        REQUIERE:
        • Historia clínica completa
        • Examen físico apropiado  
        • Evaluación de laboratorio según indicación
        • Consideración de preferencias de la paciente
        • Seguimiento médico adecuado
        """
        
        // Age + Smoking (MEC 4)
        if age >= 35 && isSmoker {
            contraindications.append("❌ CONTRAINDICACIÓN ABSOLUTA (MEC 4)")
            contraindications.append("Anticonceptivos hormonales combinados")
            contraindications.append("Razón: Edad ≥35 años + tabaquismo ≥15 cig/día")
            contraindications.append("Riesgo: Infarto agudo de miocardio, ACV")
            citations.append("WHO Medical Eligibility Criteria 2015")
            citations.append("CDC US MEC 2016; MMWR Recomm Rep. 2016;65(3):1-103")
            citations.append("Roach RE, et al. Combined oral contraceptives and cardiovascular disease. BMJ 2015;350:h2135")
            recommendations.append("✅ OPCIONES SEGURAS:")
            recommendations.append("• DIU de cobre (eficacia >99%, 10 años)")
            recommendations.append("• Implante subdérmico (3 años)")
            recommendations.append("• Píldora solo progestina")
            recommendations.append("• Métodos de barrera")
        }
        
        // Migraine with aura (MEC 4)
        if hasMigraineAura {
            contraindications.append("❌ CONTRAINDICACIÓN ABSOLUTA (MEC 4)")
            contraindications.append("Anticonceptivos hormonales combinados")
            contraindications.append("Razón: Migraña con aura")
            contraindications.append("Riesgo: Accidente cerebrovascular isquémico (RR 2.3-8.7)")
            citations.append("WHO Medical Eligibility Criteria 2015")
            citations.append("Champaloux ES, Tepper NK. Use of combined hormonal contraceptives among women with migraines and risk of ischemic stroke. Contraception. 2017;96(4):218-225")
            citations.append("Schürks M, et al. Migraine and cardiovascular disease: systematic review and meta-analysis. BMJ. 2009;339:b3914")
            recommendations.append("✅ ALTERNATIVAS SEGURAS:")
            recommendations.append("• DIU de cobre (primera línea)")
            recommendations.append("• Implante subdérmico")
            recommendations.append("• Píldora solo progestina")
            recommendations.append("• Métodos de barrera")
        }
        
        // VTE history (MEC 4)
        if hasVTEHistory {
            contraindications.append("❌ CONTRAINDICACIÓN ABSOLUTA (MEC 4)")
            contraindications.append("Anticonceptivos con estrógeno")
            contraindications.append("Razón: Historia de tromboembolismo venoso")
            contraindications.append("Riesgo: Recurrencia de TEV (RR 3.5-6.9)")
            precautions.append("⚠️ PRECAUCIÓN (MEC 2-3): Métodos solo progestina")
            precautions.append("Evaluar factores de riesgo individuales")
            citations.append("WHO Medical Eligibility Criteria 2015")
            citations.append("Van Hylckama Vlieg A, et al. The venous thrombotic risk of oral contraceptives, effects of oestrogen dose and progestogen type. BMJ. 2009;339:b2921")
            citations.append("Reid RL, et al. The use of hormonal contraceptives in women with coagulation defects. J Obstet Gynaecol Can. 2015;37(9):806-820")
            recommendations.append("✅ MÉTODOS SEGUROS:")
            recommendations.append("• DIU de cobre (preferido)")
            recommendations.append("• Métodos de barrera")
            recommendations.append("• Métodos naturales")
        }
        
        // Postpartum (MEC 4 < 21 days)
        if isPostpartum, let days = Int(postpartumDays) {
            if days < 21 {
                contraindications.append("❌ CONTRAINDICACIÓN ABSOLUTA (MEC 4)")
                contraindications.append("Anticonceptivos hormonales combinados")
                contraindications.append("Razón: Postparto <21 días")
                contraindications.append("Riesgo: Tromboembolismo venoso (RR máximo)")
                citations.append("WHO Medical Eligibility Criteria 2015")
                citations.append("ACOG Committee Opinion No. 713: Immediate Postpartum Long-Acting Reversible Contraception")
                recommendations.append("✅ OPCIONES INMEDIATAS:")
                recommendations.append("• Métodos de barrera")
                recommendations.append("• DIU (inserción inmediata o >4 semanas)")
                recommendations.append("• Implante (inmediato)")
            } else if days < 42 {
                precautions.append("⚠️ PRECAUCIÓN (MEC 2-3)")
                precautions.append("Anticonceptivos combinados 21-42 días postparto")
                precautions.append("Evaluar factores de riesgo adicionales")
            }
        }
        
        // Breastfeeding
        if isBreastfeeding {
            precautions.append("⚠️ PRECAUCIÓN (MEC 3): Anticonceptivos combinados")
            precautions.append("Durante lactancia: posible reducción cantidad/calidad leche")
            recommendations.append("✅ MÉTODOS PREFERIDOS EN LACTANCIA (MEC 1-2):")
            recommendations.append("• Píldora solo progestina")
            recommendations.append("• DIU hormonal")
            recommendations.append("• Implante subdérmico")
            recommendations.append("• DIU de cobre")
            citations.append("WHO Medical Eligibility Criteria 2015")
            citations.append("ACOG Committee Opinion No. 713")
            citations.append("Lopez LM, et al. Progestin-only contraceptives and lactation. Cochrane Database Syst Rev. 2015;(7):CD003044")
        }
        
        // Hypertension
        if hasHypertension {
            contraindications.append("❌ CONTRAINDICACIÓN (MEC 3-4)")
            contraindications.append("Anticonceptivos hormonales combinados")
            contraindications.append("Razón: Hipertensión no controlada (≥160/100 mmHg)")
            contraindications.append("Riesgo: Eventos cardiovasculares")
            citations.append("WHO Medical Eligibility Criteria 2015")
            citations.append("Roach RE, et al. Combined oral contraceptives and hypertension. BMJ 2015;350:h2145")
            recommendations.append("✅ ALTERNATIVAS (MEC 1-2):")
            recommendations.append("• DIU de cobre")
            recommendations.append("• Métodos solo progestina (evaluar individualmente)")
            recommendations.append("• Métodos de barrera")
        }
        
        // Liver disease
        if hasLiverDisease {
            contraindications.append("❌ CONTRAINDICACIÓN (MEC 4)")
            contraindications.append("Todos los anticonceptivos hormonales")
            contraindications.append("Razón: Enfermedad hepática activa")
            contraindications.append("Riesgo: Metabolismo alterado, hepatotoxicidad")
            citations.append("WHO Medical Eligibility Criteria 2015")
            citations.append("Mantha S, et al. Hepatocellular carcinoma and oral contraceptive use. BMJ. 2012;345:e4990")
            recommendations.append("✅ MÉTODOS NO HORMONALES:")
            recommendations.append("• DIU de cobre")
            recommendations.append("• Métodos de barrera")
            recommendations.append("• Esterilización (si paridad completa)")
        }
        
        // Cancer
        if hasCancer {
            contraindications.append("❌ CONTRAINDICACIÓN ABSOLUTA (MEC 4)")
            contraindications.append("Anticonceptivos hormonales")
            contraindications.append("Razón: Cáncer hormono-dependiente actual")
            contraindications.append("Riesgo: Progresión tumoral")
            citations.append("WHO Medical Eligibility Criteria 2015")
            citations.append("IARC Monographs Vol. 91: Combined Estrogen-Progestogen Contraceptives")
            citations.append("Marchbanks PA, et al. Oral contraceptives and the risk of breast cancer. N Engl J Med. 2002;346(26):2025-2032")
            recommendations.append("✅ MÉTODOS NO HORMONALES:")
            recommendations.append("• DIU de cobre")
            recommendations.append("• Métodos de barrera")
            recommendations.append("• Esterilización")
        }
        
        // Diabetes with vascular complications
        if hasDiabetes {
            contraindications.append("❌ CONTRAINDICACIÓN (MEC 3-4)")
            contraindications.append("Anticonceptivos hormonales combinados")
            contraindications.append("Razón: Diabetes con complicaciones vasculares")
            contraindications.append("Riesgo: Deterioro control glucémico, eventos CV")
            citations.append("WHO Medical Eligibility Criteria 2015")
            citations.append("Gierach GL, et al. Hormonal contraception and risk of cardiovascular disease outcomes. Diabetes Care. 2007;30(11):2785-2791")
            recommendations.append("✅ OPCIONES PREFERIDAS:")
            recommendations.append("• DIU de cobre (primera línea)")
            recommendations.append("• Métodos de barrera")
            recommendations.append("• Píldora solo progestina (con monitoreo)")
        }
        
        // Default - No contraindications
        if contraindications.isEmpty && precautions.isEmpty {
            recommendations.append("✅ SIN CONTRAINDICACIONES MEC IDENTIFICADAS")
            recommendations.append("")
            recommendations.append("📋 TODAS LAS OPCIONES DISPONIBLES (MEC 1-2):")
            recommendations.append("• Anticonceptivos orales combinados")
            recommendations.append("• Píldora solo progestina")
            recommendations.append("• DIU hormonal (LNG-IUD)")
            recommendations.append("• DIU de cobre")
            recommendations.append("• Implante subdérmico")
            recommendations.append("• Parche transdérmico")
            recommendations.append("• Anillo vaginal")
            recommendations.append("• Inyectable (DMPA)")
            recommendations.append("• Métodos de barrera")
            recommendations.append("• Métodos de abstinencia periódica")
            
            citations.append("WHO Medical Eligibility Criteria for Contraceptive Use, 5th edition, 2015")
            citations.append("Curtis KM, et al. U.S. Medical Eligibility Criteria for Contraceptive Use, 2016. MMWR Recomm Rep. 2016;65(3):1-103")
        }
        
        // Clinical guidance
        let clinicalGuidance = [
            "",
            "🏥 EVALUACIÓN CLÍNICA REQUERIDA:",
            "• Historia clínica detallada",
            "• Examen físico completo",
            "• Presión arterial",
            "• Examen pélvico (según indicación)",
            "• Laboratorios según factores de riesgo",
            "",
            "👩‍⚕️ CONSEJERÍA INTEGRAL:",
            "• Eficacia de métodos",
            "• Efectos secundarios esperados", 
            "• Señales de alarma",
            "• Instrucciones de uso",
            "• Seguimiento programado",
            "",
            "📚 REFERENCIAS PRINCIPALES:",
            "• WHO Medical Eligibility Criteria 2015",
            "• CDC US Medical Eligibility Criteria 2016", 
            "• ACOG Practice Guidelines",
            "• FSRH Clinical Effectiveness Unit Guidelines"
        ]
        
        // Compile results
        var resultComponents: [String] = []
        resultComponents.append("# EVALUACIÓN MEC - CRITERIOS DE ELEGIBILIDAD")
        resultComponents.append("**Paciente: \(age) años**")
        resultComponents.append("")
        resultComponents.append(disclaimer)
        resultComponents.append("")
        
        if !contraindications.isEmpty {
            resultComponents += contraindications
            resultComponents.append("")
        }
        
        if !precautions.isEmpty {
            resultComponents += precautions
            resultComponents.append("")
        }
        
        resultComponents += recommendations
        resultComponents.append("")
        
        if !citations.isEmpty {
            resultComponents.append("📖 REFERENCIAS CIENTÍFICAS:")
            resultComponents += citations
            resultComponents.append("")
        }
        
        resultComponents += clinicalGuidance
        
        let resultText = resultComponents.joined(separator: "\n")
        
        // Simulate processing delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.evaluationResults = resultText
            self.isEvaluating = false
            self.showingResults = true
        }
    }
}

// MARK: - Enhanced Results View with Citations
struct EnhancedMedicalResultsView: View {
    let results: String
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(results)
                        .font(.body)
                        .padding()
                        .textSelection(.enabled) // Allow text selection for copying
                }
            }
            .navigationTitle("Evaluación MEC Completa")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    EnhancedMedicalEvaluationView()
}