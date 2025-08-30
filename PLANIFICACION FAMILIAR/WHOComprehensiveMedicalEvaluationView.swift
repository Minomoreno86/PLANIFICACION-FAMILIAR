//
//  WHOComprehensiveMedicalEvaluationView.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import SwiftUI
import SwiftData

// Using shared temporary profile

struct WHOComprehensiveMedicalEvaluationView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var patientProfile = TempPatientProfile()
    @State private var evaluationResults: [TempMECDecisionResult] = []
    @State private var showingResults = false
    @State private var isEvaluating = false
    @State private var showingDisclaimer = true
    @State private var currentSection = 0
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    // Medical Disclaimer
                    if showingDisclaimer {
                        WHOMedicalDisclaimerCard(isShowing: $showingDisclaimer)
                    }
                    
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Evaluación Integral WHO MEC")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Criterios Médicos de Elegibilidad para Uso de Anticonceptivos")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text("Basado en \(ClinicalGuidelinesManager.shared.getLatestGuideline()?.name ?? "WHO MEC 2024")")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                    
                    // Basic Form
                    GroupBox("Información Básica") {
                        VStack(alignment: .leading, spacing: 15) {
                            HStack {
                                Text("Edad (años):")
                                    .fontWeight(.medium)
                                TextField("Edad", value: $patientProfile.age, format: .number)
                                    .textFieldStyle(.roundedBorder)
                            }
                            
                            if let weightKg = patientProfile.weightKg {
                                HStack {
                                    Text("Peso (kg):")
                                        .fontWeight(.medium)
                                    TextField("Peso", value: $patientProfile.weightKg, format: .number)
                                        .textFieldStyle(.roundedBorder)
                                }
                            }
                        }
                    }
                    
                    // Risk Factors
                    GroupBox("Factores de Riesgo") {
                        VStack(alignment: .leading, spacing: 12) {
                            Toggle("Hipertensión no controlada", isOn: $patientProfile.hypertensionUncontrolled)
                            Toggle("Migraña con aura", isOn: $patientProfile.migraineWithAura)
                            Toggle("Fumadora", isOn: $patientProfile.smoker)
                            Toggle("Historia de trombosis", isOn: $patientProfile.vteHistory)
                            Toggle("Diabetes", isOn: $patientProfile.diabetes)
                            Toggle("Cáncer de mama", isOn: $patientProfile.breastCancer)
                            Toggle("Enfermedad hepática", isOn: $patientProfile.liverDisease)
                            Toggle("Enfermedad cardiovascular", isOn: $patientProfile.cardiovascularDisease)
                        }
                    }
                    
                    // Evaluate Button
                    Button(action: performEvaluation) {
                        HStack {
                            if isEvaluating {
                                ProgressView()
                                    .scaleEffect(0.8)
                            }
                            Text(isEvaluating ? "Evaluando..." : "Generar Evaluación WHO MEC")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.pink)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .disabled(isEvaluating)
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("WHO MEC Evaluation")
            .sheet(isPresented: $showingResults) {
                WHOComprehensiveResultsView(results: evaluationResults, profile: patientProfile)
            }
        }
    }
    
    private func performEvaluation() {
        Task {
            isEvaluating = true
            
            // Update profile calculations
            // Perform MEC evaluation using our evaluator
            evaluationResults = MECEvaluator.evaluate(profile: patientProfile)
            
            // Save to database - temporarily commented
            // modelContext.insert(patientProfile)
            // try? modelContext.save()
            
            isEvaluating = false
            showingResults = true
        }
    }
}

// MARK: - Medical Disclaimer Card
struct WHOMedicalDisclaimerCard: View {
    @Binding var isShowing: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "cross.fill")
                    .foregroundColor(.red)
                Text("DISCLAIMER MÉDICO WHO")
                    .font(.headline)
                    .fontWeight(.bold)
                Spacer()
                Button("✕") {
                    isShowing = false
                }
            }
            
            Text("Esta herramienta implementa los Criterios Médicos de Elegibilidad (MEC) de la OMS.")
                .font(.body)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("IMPORTANTE: Esta evaluación es SOLO para apoyo clínico.")
                    .fontWeight(.semibold)
                Text("• No reemplaza el juicio clínico profesional")
                Text("• Requiere historia clínica completa")
                Text("• Consulte siempre con un profesional calificado")
            }
            .font(.body)
        }
        .padding()
        .background(Color.red.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.red.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    // let config = ModelConfiguration(isStoredInMemoryOnly: true)
    // let container = try! ModelContainer(for: PatientProfile.self, configurations: config) // Temporarily commented
    
    WHOComprehensiveMedicalEvaluationView()
        // .modelContainer(container) // Temporarily commented
}