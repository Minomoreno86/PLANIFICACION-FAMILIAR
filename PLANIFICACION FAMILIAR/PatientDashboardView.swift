//
//  PatientDashboardView.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import SwiftUI
import SwiftData

struct PatientDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var showingNewEvaluation = false
    @State private var showingPatientHistory = false
    @State private var showingClinicalGuidelines = false
    @State private var showingComprehensiveForm = false
    @State private var selectedPatient: SimplePatientProfile?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Dashboard de Pacientes")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Gestión integral de evaluaciones MEC")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    // Quick Actions
                    GroupBox("Acciones Rápidas") {
                        VStack(spacing: 12) {
                            Button(action: { showingNewEvaluation = true }) {
                                HStack {
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundColor(.green)
                                    Text("Evaluación Rápida MEC")
                                        .fontWeight(.medium)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding()
                                .background(Color.green.opacity(0.1))
                                .cornerRadius(10)
                            }
                            
                            Button(action: { showingComprehensiveForm = true }) {
                                HStack {
                                    Image(systemName: "doc.text.fill")
                                        .foregroundColor(.purple)
                                    Text("Formulario Completo")
                                        .fontWeight(.medium)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding()
                                .background(Color.purple.opacity(0.1))
                                .cornerRadius(10)
                            }
                            
                            Button(action: { showingPatientHistory = true }) {
                                HStack {
                                    Image(systemName: "clock.fill")
                                        .foregroundColor(.blue)
                                    Text("Historial de Evaluaciones")
                                        .fontWeight(.medium)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding()
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(10)
                            }
                        }
                    }
                    
                    // Statistics Cards
                    GroupBox("Estadísticas") {
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            StatCard(
                                title: "Evaluaciones",
                                value: "12",
                                color: .blue,
                                icon: "clipboard.fill"
                            )
                            
                            StatCard(
                                title: "Pacientes",
                                value: "8",
                                color: .green,
                                icon: "person.2.fill"
                            )
                            
                            StatCard(
                                title: "MEC 1-2",
                                value: "85%",
                                color: .green,
                                icon: "checkmark.circle.fill"
                            )
                            
                            StatCard(
                                title: "MEC 3-4",
                                value: "15%",
                                color: .orange,
                                icon: "exclamationmark.triangle.fill"
                            )
                        }
                    }
                    
                    // Recent Evaluations
                    GroupBox("Evaluaciones Recientes") {
                        VStack(spacing: 12) {
                            ForEach(0..<3) { index in
                                RecentEvaluationRow(
                                    patientName: "Paciente \(index + 1)",
                                    date: "Hoy",
                                    mecCategory: index == 0 ? "MEC 1" : index == 1 ? "MEC 2" : "MEC 3",
                                    method: "DIU de cobre"
                                )
                            }
                        }
                    }
                    
                    // Clinical Guidelines
                    GroupBox("Guías Clínicas Actualizadas") {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("WHO MEC 2024")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .foregroundColor(.green)
                            
                            Text("Criterios Médicos de Elegibilidad - 7ª Edición")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            HStack {
                                Text("Última actualización:")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("2024")
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .foregroundColor(.green)
                            }
                            
                            Button("Ver todas las guías") {
                                showingClinicalGuidelines = true
                            }
                            .font(.caption)
                            .foregroundColor(.blue)
                        }
                        .padding()
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(8)
                    }
                }
                .padding()
            }
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
        }
        .sheet(isPresented: $showingNewEvaluation) {
            WHOComprehensiveMedicalEvaluationView()
        }
        .sheet(isPresented: $showingPatientHistory) {
            PatientHistoryView()
        }
        .sheet(isPresented: $showingClinicalGuidelines) {
            ClinicalGuidelinesView()
        }
        .sheet(isPresented: $showingComprehensiveForm) {
            ComprehensivePatientFormView()
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Spacer()
            }
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}

struct RecentEvaluationRow: View {
    let patientName: String
    let date: String
    let mecCategory: String
    let method: String
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(patientName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(method)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(mecCategory)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(mecCategoryColor.opacity(0.2))
                    .foregroundColor(mecCategoryColor)
                    .cornerRadius(4)
                
                Text(date)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
    
    private var mecCategoryColor: Color {
        switch mecCategory {
        case "MEC 1": return .green
        case "MEC 2": return .yellow
        case "MEC 3": return .orange
        case "MEC 4": return .red
        default: return .gray
        }
    }
}

struct PatientHistoryView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                ForEach(0..<10) { index in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Paciente \(index + 1)")
                                .font(.headline)
                            Spacer()
                            Text("MEC \(index % 4 + 1)")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(Color.green.opacity(0.2))
                                .foregroundColor(.green)
                                .cornerRadius(4)
                        }
                        
                        Text("DIU de cobre")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text("Evaluado el \(Date().addingTimeInterval(-Double(index * 86400)).formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Historial")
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

#Preview {
    PatientDashboardView()
}
