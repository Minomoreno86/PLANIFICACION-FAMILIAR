//
//  ComprehensivePatientFormView.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import SwiftUI

struct ComprehensivePatientFormView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var patientProfile = ComprehensivePatientProfile()
    @State private var currentSection = 0
    @State private var showingMedicationForm = false
    @State private var showingSurgeryForm = false
    @State private var showingPreviousContraceptiveForm = false
    @State private var showingResults = false
    @State private var evaluationResults: [TempMECDecisionResult] = []
    
    private let sections = [
        "Historia Ginecológica",
        "Historia Obstétrica",
        "Condiciones Médicas",
        "Medicamentos",
        "Historia Familiar",
        "Historia Social",
        "Preferencias"
    ]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Progress Bar
                ProgressView(value: Double(currentSection + 1), total: Double(sections.count))
                    .progressViewStyle(LinearProgressViewStyle(tint: .pink))
                    .padding()
                
                // Section Title
                Text(sections[currentSection])
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding(.horizontal)
                
                // Form Content
                ScrollView {
                    VStack(spacing: 20) {
                        // Essential Info Header (always visible)
                        essentialInfoHeader
                        
                        switch currentSection {
                        case 0:
                            gynecologicalHistorySection
                        case 1:
                            obstetricHistorySection
                        case 2:
                            medicalConditionsSection
                        case 3:
                            medicationsSection
                        case 4:
                            familyHistorySection
                        case 5:
                            socialHistorySection
                        case 6:
                            preferencesSection
                        default:
                            EmptyView()
                        }
                    }
                    .padding()
                }
                
                // Navigation Buttons
                HStack {
                    if currentSection > 0 {
                        Button("Anterior") {
                            withAnimation {
                                currentSection -= 1
                            }
                        }
                        .buttonStyle(.bordered)
                    }
                    
                    Spacer()
                    
                    if currentSection < sections.count - 1 {
                        Button("Siguiente") {
                            withAnimation {
                                currentSection += 1
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    } else {
                        Button("Evaluar MEC") {
                            performEvaluation()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.pink)
                    }
                }
                .padding()
            }
            .navigationTitle("Formulario de Paciente")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
        }
        .sheet(isPresented: $showingMedicationForm) {
            MedicationFormView(medications: $patientProfile.currentMedications)
        }
        .sheet(isPresented: $showingSurgeryForm) {
            SurgeryFormView(surgeries: $patientProfile.surgicalHistory)
        }
        .sheet(isPresented: $showingPreviousContraceptiveForm) {
            PreviousContraceptiveFormView(contraceptives: $patientProfile.previousContraceptives)
        }
        .sheet(isPresented: $showingResults) {
            ComprehensiveResultsView(results: evaluationResults, profile: patientProfile)
        }
    }
    
    // MARK: - Essential Information Header
    private var essentialInfoHeader: some View {
        GroupBox("Información Esencial") {
            VStack(spacing: 12) {
                HStack {
                    Text("Fecha de Nacimiento:")
                        .fontWeight(.medium)
                    DatePicker("", selection: $patientProfile.dateOfBirth, displayedComponents: .date)
                        .labelsHidden()
                }
                
                HStack {
                    Text("Edad:")
                        .fontWeight(.medium)
                    Text("\(patientProfile.age) años")
                        .foregroundColor(.secondary)
                        .fontWeight(.semibold)
                }
                
                HStack {
                    Text("Peso (kg):")
                        .fontWeight(.medium)
                    TextField("Peso", value: $patientProfile.weightKg, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 100)
                    
                    Text("Altura (cm):")
                        .fontWeight(.medium)
                    TextField("Altura", value: $patientProfile.heightCm, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 100)
                }
                
                if let bmi = patientProfile.calculatedBMI {
                    HStack {
                        Text("IMC:")
                            .fontWeight(.medium)
                        Text(String(format: "%.1f", bmi))
                            .foregroundColor(.secondary)
                            .fontWeight(.semibold)
                    }
                }
            }
        }
    }
    
    // MARK: - Gynecological History Section
    private var gynecologicalHistorySection: some View {
        VStack(alignment: .leading, spacing: 15) {
            GroupBox("Ciclo Menstrual") {
                VStack(spacing: 12) {
                    HStack {
                        Text("Última Menstruación:")
                            .fontWeight(.medium)
                        DatePicker("", selection: Binding(
                            get: { patientProfile.lastMenstrualPeriod ?? Date() },
                            set: { patientProfile.lastMenstrualPeriod = $0 }
                        ), displayedComponents: .date)
                        .labelsHidden()
                    }
                    
                    HStack {
                        Text("Regularidad:")
                            .fontWeight(.medium)
                        Picker("Regularidad", selection: $patientProfile.menstrualRegularity) {
                            ForEach(MenstrualRegularity.allCases, id: \.self) { regularity in
                                Text(regularity.displayName).tag(regularity)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    
                    HStack {
                        Text("Duración del Ciclo:")
                            .fontWeight(.medium)
                        TextField("Días", value: $patientProfile.cycleLength, format: .number)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    HStack {
                        Text("Flujo Menstrual:")
                            .fontWeight(.medium)
                        Picker("Flujo", selection: $patientProfile.menstrualFlow) {
                            ForEach(MenstrualFlow.allCases, id: \.self) { flow in
                                Text(flow.displayName).tag(flow)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                }
            }
            
            GroupBox("Síntomas Menstruales") {
                VStack(spacing: 12) {
                    Toggle("Dismenorrea (dolor menstrual)", isOn: $patientProfile.dysmenorrhea)
                    Toggle("Menorragia (sangrado abundante)", isOn: $patientProfile.menorrhagia)
                }
            }
            
            GroupBox("Historia Anticonceptiva") {
                VStack(spacing: 12) {
                    HStack {
                        Text("Anticonceptivo Actual:")
                            .fontWeight(.medium)
                        TextField("Método actual", text: $patientProfile.currentContraceptive)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    HStack {
                        Text("Duración de Uso:")
                            .fontWeight(.medium)
                        TextField("Tiempo de uso", text: $patientProfile.contraceptiveDuration)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    Button("Agregar Anticonceptivo Previo") {
                        showingPreviousContraceptiveForm = true
                    }
                    .buttonStyle(.bordered)
                    
                    if !patientProfile.previousContraceptives.isEmpty {
                        ForEach(patientProfile.previousContraceptives) { contraceptive in
                            VStack(alignment: .leading) {
                                Text(contraceptive.name)
                                    .fontWeight(.medium)
                                Text("\(contraceptive.startDate.formatted(date: .abbreviated, time: .omitted)) - \(contraceptive.endDate?.formatted(date: .abbreviated, time: .omitted) ?? "Presente")")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Obstetric History Section
    private var obstetricHistorySection: some View {
        VStack(alignment: .leading, spacing: 15) {
            GroupBox("Historia de Embarazos") {
                VStack(spacing: 12) {
                    HStack {
                        Text("Total de Embarazos:")
                            .fontWeight(.medium)
                        TextField("Número", value: $patientProfile.pregnancies, format: .number)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    HStack {
                        Text("Partos a Término:")
                            .fontWeight(.medium)
                        TextField("Número", value: $patientProfile.fullTermDeliveries, format: .number)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    HStack {
                        Text("Partos Pretérmino:")
                            .fontWeight(.medium)
                        TextField("Número", value: $patientProfile.pretermDeliveries, format: .number)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    HStack {
                        Text("Abortos Espontáneos:")
                            .fontWeight(.medium)
                        TextField("Número", value: $patientProfile.miscarriages, format: .number)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    HStack {
                        Text("Abortos Inducidos:")
                            .fontWeight(.medium)
                        TextField("Número", value: $patientProfile.abortions, format: .number)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    HStack {
                        Text("Embarazos Ectópicos:")
                            .fontWeight(.medium)
                        TextField("Número", value: $patientProfile.ectopicPregnancies, format: .number)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    HStack {
                        Text("Cesáreas:")
                            .fontWeight(.medium)
                        TextField("Número", value: $patientProfile.cesareanSections, format: .number)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    HStack {
                        Text("Último Parto:")
                            .fontWeight(.medium)
                        DatePicker("", selection: Binding(
                            get: { patientProfile.lastDeliveryDate ?? Date() },
                            set: { patientProfile.lastDeliveryDate = $0 }
                        ), displayedComponents: .date)
                        .labelsHidden()
                    }
                }
            }
        }
    }
    
    // MARK: - Medical Conditions Section
    private var medicalConditionsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            GroupBox("Condiciones Médicas") {
                VStack(spacing: 12) {
                    Toggle("Hipertensión no controlada", isOn: $patientProfile.hypertensionUncontrolled)
                    Toggle("Migraña con aura", isOn: $patientProfile.migraineWithAura)
                    Toggle("Fumadora", isOn: $patientProfile.smoker)
                    Toggle("Historia de trombosis", isOn: $patientProfile.vteHistory)
                    Toggle("Diabetes", isOn: $patientProfile.diabetes)
                    Toggle("Cáncer de mama", isOn: $patientProfile.breastCancer)
                    Toggle("Enfermedad hepática", isOn: $patientProfile.liverDisease)
                    Toggle("Enfermedad cardiovascular", isOn: $patientProfile.cardiovascularDisease)
                    Toggle("Enfermedad tiroidea", isOn: $patientProfile.thyroidDisease)
                    Toggle("Epilepsia", isOn: $patientProfile.epilepsy)
                    Toggle("Depresión", isOn: $patientProfile.depression)
                    Toggle("Obesidad", isOn: $patientProfile.obesity)
                    Toggle("Síndrome de ovario poliquístico", isOn: $patientProfile.polycysticOvarySyndrome)
                    Toggle("Endometriosis", isOn: $patientProfile.endometriosis)
                    Toggle("Miomas uterinos", isOn: $patientProfile.fibroids)
                }
            }
            
            GroupBox("Alergias") {
                VStack(spacing: 12) {
                    ForEach(patientProfile.allergies, id: \.self) { allergy in
                        Text(allergy)
                            .padding()
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(8)
                    }
                    
                    Button("Agregar Alergia") {
                        // TODO: Implement allergy addition
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }
    
    // MARK: - Medications Section
    private var medicationsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            GroupBox("Medicamentos Actuales") {
                VStack(spacing: 12) {
                    Button("Agregar Medicamento") {
                        showingMedicationForm = true
                    }
                    .buttonStyle(.bordered)
                    
                    if !patientProfile.currentMedications.isEmpty {
                        ForEach(patientProfile.currentMedications) { medication in
                            VStack(alignment: .leading) {
                                Text(medication.name)
                                    .fontWeight(.medium)
                                Text("\(medication.dosage) - \(medication.frequency)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("Categoría: \(medication.category.displayName)")
                                    .font(.caption)
                                    .foregroundColor(.blue)
                            }
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(8)
                        }
                    }
                }
            }
            
            GroupBox("Historia Quirúrgica") {
                VStack(spacing: 12) {
                    Button("Agregar Cirugía") {
                        showingSurgeryForm = true
                    }
                    .buttonStyle(.bordered)
                    
                    if !patientProfile.surgicalHistory.isEmpty {
                        ForEach(patientProfile.surgicalHistory) { surgery in
                            VStack(alignment: .leading) {
                                Text(surgery.name)
                                    .fontWeight(.medium)
                                Text(surgery.date.formatted(date: .abbreviated, time: .omitted))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("Hospital: \(surgery.hospital)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                            .background(Color.green.opacity(0.1))
                            .cornerRadius(8)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Family History Section
    private var familyHistorySection: some View {
        VStack(alignment: .leading, spacing: 15) {
            GroupBox("Historia Familiar") {
                VStack(spacing: 12) {
                    Toggle("Cáncer de mama en familia", isOn: $patientProfile.familyHistory.breastCancer)
                    Toggle("Cáncer de ovario en familia", isOn: $patientProfile.familyHistory.ovarianCancer)
                    Toggle("Enfermedad cardiovascular en familia", isOn: $patientProfile.familyHistory.cardiovascularDisease)
                    Toggle("Diabetes en familia", isOn: $patientProfile.familyHistory.diabetes)
                    Toggle("Hipertensión en familia", isOn: $patientProfile.familyHistory.hypertension)
                    Toggle("Trombosis en familia", isOn: $patientProfile.familyHistory.thrombosis)
                    Toggle("Migraña en familia", isOn: $patientProfile.familyHistory.migraine)
                    Toggle("Depresión en familia", isOn: $patientProfile.familyHistory.depression)
                    Toggle("Enfermedad tiroidea en familia", isOn: $patientProfile.familyHistory.thyroidDisease)
                }
            }
        }
    }
    
    // MARK: - Social History Section
    private var socialHistorySection: some View {
        VStack(alignment: .leading, spacing: 15) {
            GroupBox("Historia Social") {
                VStack(spacing: 12) {
                    HStack {
                        Text("Consumo de Alcohol:")
                            .fontWeight(.medium)
                        Picker("Alcohol", selection: $patientProfile.alcoholConsumption) {
                            ForEach(AlcoholConsumption.allCases, id: \.self) { consumption in
                                Text(consumption.displayName).tag(consumption)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    
                    Toggle("Uso de drogas", isOn: $patientProfile.drugUse)
                    
                    HStack {
                        Text("Frecuencia de Ejercicio:")
                            .fontWeight(.medium)
                        Picker("Ejercicio", selection: $patientProfile.exerciseFrequency) {
                            ForEach(ExerciseFrequency.allCases, id: \.self) { frequency in
                                Text(frequency.displayName).tag(frequency)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    
                    HStack {
                        Text("Nivel de Estrés:")
                            .fontWeight(.medium)
                        Picker("Estrés", selection: $patientProfile.stressLevel) {
                            ForEach(StressLevel.allCases, id: \.self) { level in
                                Text(level.displayName).tag(level)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                }
            }
        }
    }
    
    // MARK: - Preferences Section
    private var preferencesSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            GroupBox("Preferencias Anticonceptivas") {
                VStack(spacing: 12) {
                    HStack {
                        Text("Tipo de método preferido:")
                            .fontWeight(.medium)
                        Picker("Preferencia", selection: $patientProfile.futurePregnancyPlans) {
                            Text("Hormonal").tag(FuturePregnancyPlans.planning)
                            Text("No hormonal").tag(FuturePregnancyPlans.notPlanning)
                            Text("Largo plazo").tag(FuturePregnancyPlans.undecided)
                            Text("Corto plazo").tag(FuturePregnancyPlans.completed)
                        }
                        .pickerStyle(.menu)
                    }
                    
                    HStack {
                        Text("Planes de embarazo:")
                            .fontWeight(.medium)
                        Picker("Planes", selection: $patientProfile.futurePregnancyPlans) {
                            ForEach(FuturePregnancyPlans.allCases, id: \.self) { plans in
                                Text(plans.displayName).tag(plans)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                }
            }
        }
    }
    
    // MARK: - Evaluation
    private func performEvaluation() {
        // Convert comprehensive profile to temp profile for MEC evaluation
        let tempProfile = TempPatientProfile(
            age: patientProfile.age,
            weightKg: patientProfile.weightKg,
            heightCm: patientProfile.heightCm,
            calculatedBMI: patientProfile.calculatedBMI,
            hypertensionUncontrolled: patientProfile.hypertensionUncontrolled,
            migraineWithAura: patientProfile.migraineWithAura,
            smoker: patientProfile.smoker,
            vteHistory: patientProfile.vteHistory,
            diabetes: patientProfile.diabetes,
            breastCancer: patientProfile.breastCancer,
            liverDisease: patientProfile.liverDisease,
            cardiovascularDisease: patientProfile.cardiovascularDisease
        )
        
        evaluationResults = MECEvaluator.evaluate(profile: tempProfile)
        showingResults = true
    }
}

// MARK: - Supporting Views

struct MedicationFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var medications: [Medication]
    @State private var name = ""
    @State private var dosage = ""
    @State private var frequency = ""
    @State private var startDate = Date()
    @State private var endDate: Date?
    @State private var prescribedBy = ""
    @State private var reason = ""
    @State private var category: MedicationCategory = .other
    
    var body: some View {
        NavigationView {
            Form {
                Section("Información del Medicamento") {
                    TextField("Nombre del medicamento", text: $name)
                    TextField("Dosis", text: $dosage)
                    TextField("Frecuencia", text: $frequency)
                    Picker("Categoría", selection: $category) {
                        ForEach(MedicationCategory.allCases, id: \.self) { cat in
                            Text(cat.displayName).tag(cat)
                        }
                    }
                }
                
                Section("Fechas") {
                    DatePicker("Fecha de inicio", selection: $startDate, displayedComponents: .date)
                    DatePicker("Fecha de fin (opcional)", selection: Binding(
                        get: { endDate ?? Date() },
                        set: { endDate = $0 }
                    ), displayedComponents: .date)
                }
                
                Section("Información Adicional") {
                    TextField("Prescrito por", text: $prescribedBy)
                    TextField("Razón del tratamiento", text: $reason)
                }
            }
            .navigationTitle("Nuevo Medicamento")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") {
                        let medication = Medication(
                            name: name,
                            dosage: dosage,
                            frequency: frequency,
                            startDate: startDate,
                            endDate: endDate,
                            prescribedBy: prescribedBy,
                            reason: reason,
                            category: category
                        )
                        medications.append(medication)
                        dismiss()
                    }
                    .disabled(name.isEmpty || dosage.isEmpty)
                }
            }
        }
    }
}

struct SurgeryFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var surgeries: [Surgery]
    @State private var name = ""
    @State private var date = Date()
    @State private var hospital = ""
    @State private var surgeon = ""
    @State private var complications = ""
    @State private var recoveryTime = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Información de la Cirugía") {
                    TextField("Nombre de la cirugía", text: $name)
                    DatePicker("Fecha", selection: $date, displayedComponents: .date)
                    TextField("Hospital", text: $hospital)
                    TextField("Cirujano", text: $surgeon)
                }
                
                Section("Información Adicional") {
                    TextField("Complicaciones (opcional)", text: $complications)
                    TextField("Tiempo de recuperación (opcional)", text: $recoveryTime)
                }
            }
            .navigationTitle("Nueva Cirugía")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") {
                        let surgery = Surgery(
                            name: name,
                            date: date,
                            hospital: hospital,
                            surgeon: surgeon,
                            complications: complications.isEmpty ? nil : complications,
                            recoveryTime: recoveryTime.isEmpty ? nil : recoveryTime
                        )
                        surgeries.append(surgery)
                        dismiss()
                    }
                    .disabled(name.isEmpty || hospital.isEmpty)
                }
            }
        }
    }
}

struct PreviousContraceptiveFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var contraceptives: [PreviousContraceptive]
    @State private var name = ""
    @State private var startDate = Date()
    @State private var endDate: Date?
    @State private var reasonForDiscontinuation = ""
    @State private var sideEffects: [String] = []
    @State private var effectiveness: ContraceptiveEffectiveness = .good
    
    var body: some View {
        NavigationView {
            Form {
                Section("Información del Anticonceptivo") {
                    TextField("Nombre del método", text: $name)
                    DatePicker("Fecha de inicio", selection: $startDate, displayedComponents: .date)
                    DatePicker("Fecha de fin (opcional)", selection: Binding(
                        get: { endDate ?? Date() },
                        set: { endDate = $0 }
                    ), displayedComponents: .date)
                    Picker("Efectividad", selection: $effectiveness) {
                        ForEach(ContraceptiveEffectiveness.allCases, id: \.self) { eff in
                            Text(eff.displayName).tag(eff)
                        }
                    }
                }
                
                Section("Información Adicional") {
                    TextField("Razón de discontinuación", text: $reasonForDiscontinuation)
                }
            }
            .navigationTitle("Anticonceptivo Previo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") {
                        let contraceptive = PreviousContraceptive(
                            name: name,
                            startDate: startDate,
                            endDate: endDate,
                            reasonForDiscontinuation: reasonForDiscontinuation,
                            sideEffects: sideEffects,
                            effectiveness: effectiveness
                        )
                        contraceptives.append(contraceptive)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}

struct ComprehensiveResultsView: View {
    let results: [TempMECDecisionResult]
    let profile: ComprehensivePatientProfile
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Patient Summary
                    GroupBox("Resumen del Paciente") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("\(profile.firstName) \(profile.lastName)")
                                .font(.headline)
                            Text("Edad: \(profile.age) años")
                            if let bmi = profile.calculatedBMI {
                                Text("IMC: \(String(format: "%.1f", bmi))")
                            }
                            Text("Condiciones médicas: \(profile.getActiveMedicalConditions().count)")
                        }
                    }
                    
                    // MEC Results
                    GroupBox("Resultados MEC") {
                        ForEach(results) { result in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(result.method.displayName)
                                        .font(.headline)
                                    Spacer()
                                    Text(result.mec.displayName)
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 2)
                                        .background(result.mec.color.opacity(0.2))
                                        .foregroundColor(result.mec.color)
                                        .cornerRadius(4)
                                }
                                
                                if !result.reasons.isEmpty {
                                    Text("Razones: \(result.reasons.joined(separator: ", "))")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                        }
                    }
                    
                    // Medication Interactions
                    if !profile.currentMedications.isEmpty {
                        GroupBox("Interacciones de Medicamentos") {
                            let interactions = profile.getMedicationInteractions()
                            if interactions.isEmpty {
                                Text("No se detectaron interacciones significativas")
                                    .foregroundColor(.green)
                            } else {
                                ForEach(interactions) { interaction in
                                    VStack(alignment: .leading, spacing: 8) {
                                        HStack {
                                            Text(interaction.medication.name)
                                                .font(.headline)
                                            Spacer()
                                            Text(interaction.severity.displayName)
                                                .font(.caption)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 2)
                                                .background(Color(interaction.severity.color).opacity(0.2))
                                                .foregroundColor(Color(interaction.severity.color))
                                                .cornerRadius(4)
                                        }
                                        
                                        Text(interaction.description)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                        
                                        Text("Recomendación: \(interaction.recommendation)")
                                            .font(.caption)
                                            .foregroundColor(.blue)
                                    }
                                    .padding()
                                    .background(Color.orange.opacity(0.1))
                                    .cornerRadius(8)
                                }
                            }
                        }
                    }
                    
                    // Pregnancy Risk
                    GroupBox("Riesgo de Embarazo") {
                        let pregnancyRisk = profile.getPregnancyRisk()
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Nivel de Riesgo:")
                                    .font(.headline)
                                Spacer()
                                Text(pregnancyRisk.level.displayName)
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2)
                                    .background(Color(pregnancyRisk.level.color).opacity(0.2))
                                    .foregroundColor(Color(pregnancyRisk.level.color))
                                    .cornerRadius(4)
                            }
                            
                            if !pregnancyRisk.factors.isEmpty {
                                Text("Factores de riesgo:")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                ForEach(pregnancyRisk.factors, id: \.self) { factor in
                                    Text("• \(factor)")
                                        .font(.caption)
                                }
                            }
                            
                            if !pregnancyRisk.recommendations.isEmpty {
                                Text("Recomendaciones:")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                ForEach(pregnancyRisk.recommendations, id: \.self) { recommendation in
                                    Text("• \(recommendation)")
                                        .font(.caption)
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Resultados Completos")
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
    ComprehensivePatientFormView()
}
