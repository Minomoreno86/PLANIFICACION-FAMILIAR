//
//  WHOComprehensiveResultsView.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//  Based on WHO Medical Eligibility Criteria for Contraceptive Use, 5th Edition 2015
//

import SwiftUI
import SwiftData

// Import shared models

// MARK: - Using Shared Temporary Models
// TODO: These should be moved to shared models once proper architecture is implemented

struct WHOComprehensiveResultsView: View {
    let results: [TempMECDecisionResult]
    let profile: TempPatientProfile
    
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab = 0
    @State private var showingDetailedEvaluation = false
    @State private var selectedMethod: TempContraceptiveMethod?
    @State private var showingCounselingView = false
    
    private var recommendedMethods: [TempMECDecisionResult] {
        results.filter { $0.mec == .category1 || $0.mec == .category2 }
    }
    
    private var cautionMethods: [TempMECDecisionResult] {
        results.filter { $0.mec == .category3 }
    }
    
    private var contraindicatedMethods: [TempMECDecisionResult] {
        results.filter { $0.mec == .category4 }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    // Header with Patient Summary
                    PatientSummaryCard(profile: profile)
                    
                    // Clinical Decision Summary
                    ClinicalDecisionSummaryCard(
                        recommendedCount: recommendedMethods.count,
                        cautionCount: cautionMethods.count,
                        contraindicatedCount: contraindicatedMethods.count
                    )
                    
                    // Results Tabs
                    TabView(selection: $selectedTab) {
                        
                        // Recommended Methods (MEC 1-2)
                        RecommendedMethodsSection(methods: recommendedMethods, onMethodTap: showMethodDetails)
                            .tag(0)
                        
                        // Methods Requiring Caution (MEC 3)
                        CautionMethodsSection(methods: cautionMethods, onMethodTap: showMethodDetails)
                            .tag(1)
                        
                        // Contraindicated Methods (MEC 4)
                        ContraindicatedMethodsSection(methods: contraindicatedMethods, onMethodTap: showMethodDetails)
                            .tag(2)
                        
                        // Clinical Counseling Points
                        ClinicalCounselingSection(profile: profile)
                            .tag(3)
                    }
                    .tabViewStyle(PageTabViewStyle())
                    .frame(height: 500)
                    
                    // Tab Navigation
                    HStack {
                        TabButton(title: "Recomendados (\(recommendedMethods.count))", isSelected: selectedTab == 0) {
                            selectedTab = 0
                        }
                        TabButton(title: "Precaución (\(cautionMethods.count))", isSelected: selectedTab == 1) {
                            selectedTab = 1
                        }
                        TabButton(title: "Contraindicados (\(contraindicatedMethods.count))", isSelected: selectedTab == 2) {
                            selectedTab = 2
                        }
                        TabButton(title: "Consejería", isSelected: selectedTab == 3) {
                            selectedTab = 3
                        }
                    }
                    
                    // Action Buttons
                    ActionButtonsSection(
                        onShowCounseling: { showingCounselingView = true },
                        onExportReport: exportWHOReport
                    )
                }
                .padding()
            }
            .navigationTitle("Resultados WHO MEC")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
            // TEMPORARILY COMMENTED OUT - Missing view dependencies
            // .sheet(isPresented: $showingDetailedEvaluation) {
            //     if let method = selectedMethod {
            //         MethodDetailedEvaluationView(
            //             method: method,
            //             result: results.first { $0.method == method }!,
            //             profile: profile
            //         )
            //     }
            // }
            // .sheet(isPresented: $showingCounselingView) {
            //     PatientCounselingView(profile: profile, recommendedMethods: recommendedMethods)
            // }
        }
    }
    
    private func showMethodDetails(_ method: TempContraceptiveMethod) {
        selectedMethod = method
        showingDetailedEvaluation = true
    }
    
    private func exportWHOReport() {
        // Implementation for exporting WHO MEC report
        // This could generate a PDF or text report
    }
}

// MARK: - Patient Summary Card
struct PatientSummaryCard: View {
    let profile: TempPatientProfile
    
    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "person.circle.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                    
                    VStack(alignment: .leading) {
                        Text("Paciente: \(profile.age) años")
                            .font(.headline)
                        if let bmi = profile.calculatedBMI {
                            Text("IMC: \(String(format: "%.1f", bmi))")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing) {
                        Text("Evaluación WHO MEC")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(Date(), style: .date)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                // Active Conditions Summary
                let activeConditions = profile.getActiveMedicalConditions()
                if !activeConditions.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Condiciones médicas activas (\(activeConditions.count)):")
                            .font(.caption)
                            .fontWeight(.semibold)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(activeConditions.prefix(5), id: \.self) { condition in
                                    Text(condition)
                                        .font(.caption2)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.orange.opacity(0.2))
                                        .cornerRadius(8)
                                }
                                
                                if activeConditions.count > 5 {
                                    Text("... +\(activeConditions.count - 5) más")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Clinical Decision Summary Card
struct ClinicalDecisionSummaryCard: View {
    let recommendedCount: Int
    let cautionCount: Int
    let contraindicatedCount: Int
    
    var body: some View {
        GroupBox("Resumen Clínico WHO MEC") {
            HStack(spacing: 20) {
                VStack {
                    Text("\(recommendedCount)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                    Text("Recomendados")
                        .font(.caption)
                    Text("MEC 1-2")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                Divider()
                
                VStack {
                    Text("\(cautionCount)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                    Text("Precaución")
                        .font(.caption)
                    Text("MEC 3")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                Divider()
                
                VStack {
                    Text("\(contraindicatedCount)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.red)
                    Text("Contraindicados")
                        .font(.caption)
                    Text("MEC 4")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
}

// MARK: - Recommended Methods Section
struct RecommendedMethodsSection: View {
    let methods: [TempMECDecisionResult]
    let onMethodTap: (TempContraceptiveMethod) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Métodos Recomendados")
                .font(.title2)
                .fontWeight(.semibold)
            
            if methods.isEmpty {
                EmptyStateView(
                    icon: "exclamationmark.triangle",
                    title: "Sin métodos recomendados",
                    message: "Las condiciones médicas actuales requieren evaluación especializada."
                )
            } else {
                ForEach(methods, id: \.method) { result in
                    MethodRecommendationCard(
                        result: result,
                        onTap: { onMethodTap(result.method) }
                    )
                }
            }
        }
    }
}

// MARK: - Caution Methods Section
struct CautionMethodsSection: View {
    let methods: [TempMECDecisionResult]
    let onMethodTap: (TempContraceptiveMethod) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Métodos que Requieren Precaución")
                .font(.title2)
                .fontWeight(.semibold)
            
            if methods.isEmpty {
                EmptyStateView(
                    icon: "checkmark.shield",
                    title: "Excelente perfil de seguridad",
                    message: "No hay métodos que requieran precaución especial."
                )
            } else {
                ForEach(methods, id: \.id) { result in
                    MethodCautionCard(
                        result: result,
                        onTap: { onMethodTap(result.method) }
                    )
                }
            }
        }
    }
}

// MARK: - Contraindicated Methods Section
struct ContraindicatedMethodsSection: View {
    let methods: [TempMECDecisionResult]
    let onMethodTap: (TempContraceptiveMethod) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Métodos Contraindicados")
                .font(.title2)
                .fontWeight(.semibold)
            
            if methods.isEmpty {
                EmptyStateView(
                    icon: "heart.circle",
                    title: "Perfil médico favorable",
                    message: "No hay contraindicaciones absolutas identificadas."
                )
            } else {
                Text("❌ IMPORTANTE: Los siguientes métodos están contraindicados según WHO MEC 2015")
                    .font(.subheadline)
                    .foregroundColor(.red)
                    .padding(.vertical, 8)
                
                ForEach(methods, id: \.method) { result in
                    MethodContraindicationCard(
                        result: result,
                        onTap: { onMethodTap(result.method) }
                    )
                }
            }
        }
    }
}

// MARK: - Clinical Counseling Section
struct ClinicalCounselingSection: View {
    let profile: TempPatientProfile
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Puntos de Consejería Clínica")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Evaluación completa WHO MEC realizada para paciente de \(profile.age) años.")
                .font(.body)
        }
    }
}

// MARK: - Simplified Supporting Views
struct MethodRecommendationCard: View {
    let result: TempMECDecisionResult
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(result.method.displayName)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text("MEC \(result.mec.rawValue)")
                        .font(.subheadline)
                        .foregroundColor(.green)
                        .fontWeight(.semibold)
                }
                
                Spacer()
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(.green)
            }
            .padding()
            .background(Color.green.opacity(0.1))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct MethodCautionCard: View {
    let result: TempMECDecisionResult
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(result.method.displayName)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text("MEC \(result.mec.rawValue) - PRECAUCIÓN")
                        .font(.subheadline)
                        .foregroundColor(.orange)
                        .fontWeight(.semibold)
                }
                
                Spacer()
                
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.title2)
                    .foregroundColor(.orange)
            }
            .padding()
            .background(Color.orange.opacity(0.1))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct MethodContraindicationCard: View {
    let result: TempMECDecisionResult
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(result.method.displayName)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text("MEC \(result.mec.rawValue) - CONTRAINDICADO")
                        .font(.subheadline)
                        .foregroundColor(.red)
                        .fontWeight(.semibold)
                }
                
                Spacer()
                
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(.red)
            }
            .padding()
            .background(Color.red.opacity(0.1))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
            
            Text(message)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity)
    }
}

struct TabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color.clear)
                .cornerRadius(8)
        }
    }
}

struct ActionButtonsSection: View {
    let onShowCounseling: () -> Void
    let onExportReport: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            Button(action: onShowCounseling) {
                HStack {
                    Image(systemName: "person.2.circle")
                    Text("Ver Consejería Completa")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            
            Button(action: onExportReport) {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                    Text("Exportar Reporte WHO MEC")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.secondary)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
        }
    }
}

#Preview {
    let sampleResults: [TempMECDecisionResult] = [
        TempMECDecisionResult(
            method: .cuIUD,
            mec: .category1,
            reasons: ["✅ RECOMENDADO: Método sin restricciones médicas"],
            citations: [],
            contraindications: [],
            precautions: [],
            supportingConditions: []
        ),
        TempMECDecisionResult(
            method: .coc_2ndGen,
            mec: .category4,
            reasons: ["❌ CONTRAINDICADO: Hipertensión no controlada"],
            citations: [],
            contraindications: ["hypertension_uncontrolled"],
            precautions: [],
            supportingConditions: []
        )
    ]
    
    let sampleProfile = TempPatientProfile(age: 35, calculatedBMI: 28.5)
    
    WHOComprehensiveResultsView(results: sampleResults, profile: sampleProfile)
}