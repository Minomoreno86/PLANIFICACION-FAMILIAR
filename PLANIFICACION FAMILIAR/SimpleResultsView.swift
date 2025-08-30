//
//  SimpleResultsView.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import SwiftUI

struct SimpleResultsView: View {
    let results: [String] // Temporary: was [SimpleEvaluationResult]
    // let profile: SimplePatientProfile // Temporarily commented
    
    @Environment(\.dismiss) private var dismiss
    
    private var recommendedMethods: [String] { // Temporary: was [SimpleEvaluationResult]
        return []
    }
    
    private var cautionMethods: [String] { // Temporary: was [SimpleEvaluationResult]
        return []
    }
    
    private var contraindicatedMethods: [String] { // Temporary: was [SimpleEvaluationResult]
        return []
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Resultados WHO MEC")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Evaluación basada en criterios médicos de elegibilidad")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    // Patient Summary
                    GroupBox("Resumen del Paciente") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Edad: 25 años") // Temporary: was profile.age
                            
                            // if let bmi = profile.calculatedBMI {
                            //     Text("IMC: \(String(format: "%.1f", bmi))")
                            // }
                            
                            // let riskFactors = profile.getActiveRiskFactors()
                            let riskFactors: [String] = [] // Temporary empty array
                            if !riskFactors.isEmpty {
                                Text("Factores de riesgo:")
                                    .fontWeight(.semibold)
                                ForEach(riskFactors, id: \.self) { risk in
                                    Text("• \(risk)")
                                        .foregroundColor(.orange)
                                }
                            }
                        }
                    }
                    
                    // Results Summary
                    HStack(spacing: 20) {
                        VStack {
                            Text("\(recommendedMethods.count)")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.green)
                            Text("Recomendados")
                                .font(.caption)
                        }
                        
                        VStack {
                            Text("\(cautionMethods.count)")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.orange)
                            Text("Precaución")
                                .font(.caption)
                        }
                        
                        VStack {
                            Text("\(contraindicatedMethods.count)")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.red)
                            Text("Contraindicados")
                                .font(.caption)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    
                    // Recommended Methods - Temporarily simplified
                    if !recommendedMethods.isEmpty {
                        GroupBox("Métodos Recomendados") {
                            Text("Sección temporalmente simplificada")
                        }
                    }
                    
                    // Caution Methods - Temporarily simplified
                    if !cautionMethods.isEmpty {
                        GroupBox("Métodos que Requieren Precaución") {
                            Text("Sección temporalmente simplificada")
                        }
                    }
                    
                    // Contraindicated Methods - Temporarily simplified
                    if !contraindicatedMethods.isEmpty {
                        GroupBox("Métodos Contraindicados") {
                            Text("❌ IMPORTANTE: Sección temporalmente simplificada")
                                .foregroundColor(.red)
                        }
                    }
                    
                    // Medical Disclaimer
                    GroupBox("Importante") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("⚠️ Esta evaluación es solo para apoyo clínico")
                                .fontWeight(.semibold)
                                .foregroundColor(.red)
                            
                            Text("• No reemplaza la consulta médica profesional")
                            Text("• Siempre consulte con un profesional de salud calificado")
                            Text("• Basado en WHO MEC 2015")
                        }
                        .font(.caption)
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Resultados MEC")
            .toolbar {
                ToolbarItem(placement: .automatic) { // Changed from .navigationBarTrailing for macOS compatibility
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    // let sampleProfile = SimplePatientProfile(age: 35) // Temporarily commented
    // sampleProfile.smoker = true
    // sampleProfile.hypertensionUncontrolled = true
    
    let sampleResults = ["Resultado de ejemplo"] // Temporary: was SimpleMECEvaluator.evaluate(profile: sampleProfile)
    
    SimpleResultsView(results: sampleResults) // Removed profile parameter temporarily
}