//
//  PatientCounselingView.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//  Based on WHO Family Planning: A Global Handbook for Providers 2022
//

import SwiftUI

struct PatientCounselingView: View {
    let profile: PatientProfile
    let recommendedMethods: [MECDecisionResult]
    
    @Environment(\.dismiss) private var dismiss
    @State private var selectedSection = 0
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    // WHO Counseling Header
                    WHOCounselingHeaderCard()
                    
                    // Counseling Sections
                    TabView(selection: $selectedSection) {
                        
                        // Method Selection Counseling
                        MethodSelectionCounselingSection(recommendedMethods: recommendedMethods)
                            .tag(0)
                        
                        // Health Benefits & Risks
                        HealthBenefitsRisksSection(profile: profile, methods: recommendedMethods)
                            .tag(1)
                        
                        // Usage Instructions
                        UsageInstructionsSection(methods: recommendedMethods)
                            .tag(2)
                        
                        // Emergency & Follow-up
                        EmergencyFollowUpSection()
                            .tag(3)
                    }
                    .tabViewStyle(PageTabViewStyle())
                    .frame(height: 400)
                    
                    // Navigation Buttons
                    HStack {
                        TabButton(title: "Selección", isSelected: selectedSection == 0) { selectedSection = 0 }
                        TabButton(title: "Beneficios", isSelected: selectedSection == 1) { selectedSection = 1 }
                        TabButton(title: "Uso", isSelected: selectedSection == 2) { selectedSection = 2 }
                        TabButton(title: "Emergencia", isSelected: selectedSection == 3) { selectedSection = 3 }
                    }
                }
                .padding()
            }
            .navigationTitle("Consejería WHO")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }
}

// MARK: - WHO Counseling Header
struct WHOCounselingHeaderCard: View {
    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "heart.text.square")
                        .font(.title2)
                        .foregroundColor(.pink)
                    
                    VStack(alignment: .leading) {
                        Text("Consejería en Planificación Familiar")
                            .font(.headline)
                            .fontWeight(.bold)
                        Text("Según WHO Family Planning Handbook 2022")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Text("Esta consejería está basada en las mejores prácticas de la OMS para proporcionar información completa, precisa y comprensible sobre opciones anticonceptivas.")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Method Selection Counseling Section
struct MethodSelectionCounselingSection: View {
    let recommendedMethods: [MECDecisionResult]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Selección de Método")
                .font(.title2)
                .fontWeight(.semibold)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    
                    GroupBox("Métodos Recomendados Para Usted") {
                        if recommendedMethods.isEmpty {
                            Text("Se requiere evaluación médica adicional para determinar métodos seguros.")
                                .foregroundColor(.orange)
                        } else {
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(recommendedMethods.prefix(3), id: \.method) { result in
                                    HStack {
                                        Image(systemName: result.mec == .category1 ? "checkmark.circle.fill" : "info.circle.fill")
                                            .foregroundColor(result.mec == .category1 ? .green : .blue)
                                        
                                        VStack(alignment: .leading) {
                                            Text(result.method.displayName)
                                                .fontWeight(.semibold)
                                            Text("Eficacia: \(result.method.efficacy)")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                    GroupBox("Criterios de Selección WHO") {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("• Preferencias personales y estilo de vida")
                            Text("• Condiciones médicas y historial")
                            Text("• Eficacia deseada del método")
                            Text("• Duración deseada de anticoncepción")
                            Text("• Reversibilidad")
                            Text("• Costo y disponibilidad")
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Health Benefits & Risks Section
struct HealthBenefitsRisksSection: View {
    let profile: PatientProfile
    let methods: [MECDecisionResult]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Beneficios y Riesgos")
                .font(.title2)
                .fontWeight(.semibold)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    
                    GroupBox("Beneficios de Salud") {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("• Prevención de embarazos no deseados")
                            Text("• Reducción de mortalidad materna")
                            Text("• Espaciamiento saludable de embarazos")
                            Text("• Beneficios no anticonceptivos específicos del método")
                            Text("• Mejora en calidad de vida y autonomía")
                        }
                    }
                    
                    GroupBox("Consideraciones de Riesgo Personalizadas") {
                        VStack(alignment: .leading, spacing: 6) {
                            if profile.smoker {
                                Text("⚠️ Tabaquismo: Aumenta riesgo cardiovascular con métodos hormonales combinados")
                                    .foregroundColor(.orange)
                            }
                            
                            if let bmi = profile.calculatedBMI, bmi >= 30 {
                                Text("⚠️ Obesidad: Puede afectar eficacia de algunos métodos")
                                    .foregroundColor(.orange)
                            }
                            
                            if profile.hypertensionUncontrolled {
                                Text("❌ Hipertensión: Contraindicación para métodos con estrógeno")
                                    .foregroundColor(.red)
                            }
                            
                            Text("✅ Riesgos son mínimos con métodos apropiados según WHO MEC")
                                .foregroundColor(.green)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Usage Instructions Section
struct UsageInstructionsSection: View {
    let methods: [MECDecisionResult]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Instrucciones de Uso")
                .font(.title2)
                .fontWeight(.semibold)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(Array(methods.prefix(2).enumerated()), id: \.offset) { index, result in
                        GroupBox(result.method.displayName) {
                            VStack(alignment: .leading, spacing: 6) {
                                switch result.method {
                                case .cuIUD:
                                    Text("• Inserción por profesional capacitado")
                                    Text("• Verificar hilos mensualmente")
                                    Text("• Duración: 10-12 años")
                                    Text("• Remoción cuando lo desee")
                                    
                                case .coc_2ndGen, .coc_3rdGen:
                                    Text("• Tomar diariamente a la misma hora")
                                    Text("• Iniciar el primer día de menstruación")
                                    Text("• Si olvida: tomar lo antes posible")
                                    Text("• Método de respaldo si >12h de retraso")
                                    
                                case .implant:
                                    Text("• Inserción subdérmica en brazo")
                                    Text("• Eficacia inmediata si se inserta días 1-5 del ciclo")
                                    Text("• Duración: 3 años")
                                    Text("• Cambios menstruales son normales")
                                    
                                default:
                                    Text("• Consultar guía específica del método")
                                    Text("• Uso consistente y correcto esencial")
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Emergency & Follow-up Section
struct EmergencyFollowUpSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Emergencia y Seguimiento")
                .font(.title2)
                .fontWeight(.semibold)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    
                    GroupBox("Signos de Alarma - Buscar Atención Inmediata") {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("🚨 DOLOR TORÁCICO INTENSO")
                                .foregroundColor(.red)
                                .fontWeight(.semibold)
                            Text("🚨 DIFICULTAD RESPIRATORIA SEVERA")
                                .foregroundColor(.red)
                                .fontWeight(.semibold)
                            Text("🚨 CEFALEA INTENSA NUEVA")
                                .foregroundColor(.red)
                                .fontWeight(.semibold)
                            Text("🚨 ALTERACIONES VISUALES")
                                .foregroundColor(.red)
                                .fontWeight(.semibold)
                            Text("🚨 DOLOR ABDOMINAL SEVERO")
                                .foregroundColor(.red)
                                .fontWeight(.semibold)
                        }
                    }
                    
                    GroupBox("Contactos de Emergencia") {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("• Servicios de emergencia: 911")
                            Text("• Centro de salud reproductiva")
                            Text("• Línea directa planificación familiar")
                            Text("• Médico de cabecera o ginecólogo")
                        }
                    }
                    
                    GroupBox("Programa de Seguimiento") {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("• Primera consulta: 1-3 meses")
                            Text("• Seguimiento rutinario: 6-12 meses")
                            Text("• Consulta ante efectos adversos")
                            Text("• Reevaluación ante cambios médicos")
                            Text("• Renovación o cambio de método")
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    let sampleResults: [MECDecisionResult] = [
        MECDecisionResult(
            method: ContraceptiveMethod.cuIUD,
            mec: MECCategory.category1,
            reasons: ["✅ RECOMENDADO"],
            citations: [],
            contraindications: [],
            precautions: [],
            supportingConditions: []
        )
    ]
    
    let sampleProfile = PatientProfile(age: 25)
    
    PatientCounselingView(
        profile: sampleProfile,
        recommendedMethods: sampleResults
    )
}