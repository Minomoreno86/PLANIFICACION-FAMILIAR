//
//  SimpleContentView.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import SwiftUI

struct SimpleContentView: View {
    @State private var showingPatientDashboard = false
    @State private var showingClinicalGuidelines = false
    @State private var showingEvidenceDatabase = false
    @State private var showingEnhancedEvaluation = false
    @State private var selectedFeature: FeatureCard?
    @State private var isAnimating = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.pink.opacity(0.1),
                        Color.purple.opacity(0.05),
                        Color.blue.opacity(0.1)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 30) {
                        
                        // Hero Section
                        heroSection
                        
                        // Main Features Grid
                        mainFeaturesSection
                        
                        // Statistics Section
                        statisticsSection
                        
                        // Clinical Guidelines Preview
                        clinicalGuidelinesPreview
                        
                        // Footer
                        footerSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 50)
                }
            }
            .navigationTitle("")
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showingPatientDashboard) {
            PatientDashboardView()
        }
        .sheet(isPresented: $showingClinicalGuidelines) {
            ClinicalGuidelinesView()
        }
        .sheet(isPresented: $showingEvidenceDatabase) {
            EvidenceDatabaseView()
        }
        .sheet(isPresented: $showingEnhancedEvaluation) {
            WHOComprehensiveMedicalEvaluationView()
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0)) {
                isAnimating = true
            }
        }
    }
    
    // MARK: - Hero Section
    private var heroSection: some View {
        VStack(spacing: 20) {
            // Logo and Title
            VStack(spacing: 15) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.pink, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .scaleEffect(isAnimating ? 1.0 : 0.5)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8), value: isAnimating)
                
                VStack(spacing: 8) {
                    Text("GYNEVIA")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.pink, .purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    
                    Text("Planificación Familiar Basada en Evidencia")
                        .font(.title3)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .opacity(isAnimating ? 1.0 : 0.0)
                .animation(.easeInOut(duration: 0.8).delay(0.3), value: isAnimating)
            }
            
            // Subtitle
            Text("Sistema integral de evaluación MEC con guías clínicas actualizadas y evidencia médica de alta calidad")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
                .opacity(isAnimating ? 1.0 : 0.0)
                .animation(.easeInOut(duration: 0.8).delay(0.5), value: isAnimating)
        }
        .padding(.top, 20)
    }
    
    // MARK: - Main Features Section
    private var mainFeaturesSection: some View {
        VStack(spacing: 20) {
            Text("Funcionalidades Principales")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 20) {
                FeatureCard(
                    title: "Dashboard de Pacientes",
                    subtitle: "Gestión integral de evaluaciones",
                    icon: "person.2.fill",
                    color: .blue,
                    action: { showingPatientDashboard = true }
                )
                
                FeatureCard(
                    title: "Guías Clínicas",
                    subtitle: "WHO MEC 2024 + Evidencia",
                    icon: "book.fill",
                    color: .purple,
                    action: { showingClinicalGuidelines = true }
                )
                
                FeatureCard(
                    title: "Base de Evidencia",
                    subtitle: "Estudios médicos actualizados",
                    icon: "magnifyingglass",
                    color: .orange,
                    action: { showingEvidenceDatabase = true }
                )
            }
        }
        .opacity(isAnimating ? 1.0 : 0.0)
        .animation(.easeInOut(duration: 0.8).delay(0.7), value: isAnimating)
    }
    

    
    // MARK: - Statistics Section
    private var statisticsSection: some View {
        VStack(spacing: 20) {
            Text("Estadísticas del Sistema")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 15) {
                StatisticCard(
                    value: "2024",
                    label: "Guías Actualizadas",
                    icon: "calendar",
                    color: .green
                )
                
                StatisticCard(
                    value: "50+",
                    label: "Criterios MEC",
                    icon: "checklist",
                    color: .blue
                )
                
                StatisticCard(
                    value: "100%",
                    label: "Evidencia Basada",
                    icon: "shield.checkered",
                    color: .purple
                )
            }
        }
        .opacity(isAnimating ? 1.0 : 0.0)
        .animation(.easeInOut(duration: 0.8).delay(0.9), value: isAnimating)
    }
    
    // MARK: - Clinical Guidelines Preview
    private var clinicalGuidelinesPreview: some View {
        VStack(spacing: 20) {
            Text("Guías Clínicas Actualizadas")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            VStack(spacing: 15) {
                GuidelineCard(
                    title: "WHO MEC 2024",
                    subtitle: "7ª Edición - Criterios más recientes",
                    year: "2024",
                    organization: "OMS",
                    action: { showingClinicalGuidelines = true }
                )
                
                GuidelineCard(
                    title: "ACOG Practice Bulletin 206",
                    subtitle: "Anticoncepción en condiciones médicas",
                    year: "2023",
                    organization: "ACOG",
                    action: { showingClinicalGuidelines = true }
                )
                
                GuidelineCard(
                    title: "CDC MEC 2023",
                    subtitle: "Criterios estadounidenses actualizados",
                    year: "2023",
                    organization: "CDC",
                    action: { showingClinicalGuidelines = true }
                )
            }
        }
        .opacity(isAnimating ? 1.0 : 0.0)
        .animation(.easeInOut(duration: 0.8).delay(1.3), value: isAnimating)
    }
    
    // MARK: - Footer Section
    private var footerSection: some View {
        VStack(spacing: 15) {
            Divider()
                .padding(.vertical, 10)
            
            VStack(spacing: 10) {
                Text("Gynevia - Sistema de Planificación Familiar")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("Basado en evidencia médica de alta calidad")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 20) {
                    Label("WHO MEC 2024", systemImage: "checkmark.shield")
                        .font(.caption)
                        .foregroundColor(.green)
                    
                    Label("Evidencia Actualizada", systemImage: "book.closed")
                        .font(.caption)
                        .foregroundColor(.blue)
                    
                    Label("Seguro y Confiable", systemImage: "lock.shield")
                        .font(.caption)
                        .foregroundColor(.purple)
                }
            }
        }
        .opacity(isAnimating ? 1.0 : 0.0)
        .animation(.easeInOut(duration: 0.8).delay(1.5), value: isAnimating)
    }
}

// MARK: - Supporting Views

struct FeatureCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 15) {
                Image(systemName: icon)
                    .font(.system(size: 30))
                    .foregroundColor(color)
                
                VStack(spacing: 5) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(20)
                                .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.systemBackground))
                            .shadow(color: color.opacity(0.2), radius: 8, x: 0, y: 4)
                    )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(color.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}



struct StatisticCard: View {
    let value: String
    let label: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(15)
                    .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemBackground))
                    .shadow(color: color.opacity(0.1), radius: 4, x: 0, y: 2)
            )
    }
}

struct GuidelineCard: View {
    let title: String
    let subtitle: String
    let year: String
    let organization: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 15) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(year)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.green.opacity(0.2))
                        .cornerRadius(4)
                    
                    Text(organization)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .padding(15)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(uiColor: .systemBackground))
                    .shadow(color: .gray.opacity(0.1), radius: 4, x: 0, y: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    SimpleContentView()
}
