//
//  MedicationInteractionEvaluator.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import Foundation

// MARK: - Medication Interaction Evaluator
class MedicationInteractionEvaluator {
    
    static func evaluateInteraction(
        medication: Medication,
        contraceptive: TempContraceptiveMethod,
        patientProfile: ComprehensivePatientProfile
    ) -> MedicationInteraction {
        
        // MARK: - Known Drug Interactions Database
        let interactions = getKnownInteractions(medication: medication, contraceptive: contraceptive)
        
        // MARK: - Evaluate based on medication category
        let categoryInteraction = evaluateCategoryInteraction(
            category: medication.category,
            contraceptive: contraceptive,
            patientProfile: patientProfile
        )
        
        // MARK: - Combine and prioritize interactions
        let finalInteraction = combineInteractions(
            knownInteractions: interactions,
            categoryInteraction: categoryInteraction,
            medication: medication,
            contraceptive: contraceptive
        )
        
        return finalInteraction
    }
    
    // MARK: - Known Drug Interactions
    private static func getKnownInteractions(
        medication: Medication,
        contraceptive: TempContraceptiveMethod
    ) -> [MedicationInteraction] {
        
        var interactions: [MedicationInteraction] = []
        
        // MARK: - Antibiotics
        if medication.category == .antibiotics {
            let antibioticInteractions = [
                "rifampin", "rifampicin", "rifabutin", "rifapentine"
            ]
            
            if antibioticInteractions.contains(medication.name.lowercased()) {
                interactions.append(MedicationInteraction(
                    medication: medication,
                    contraceptive: contraceptive,
                    severity: .major,
                    description: "Rifampicinas reducen la eficacia de anticonceptivos hormonales",
                    recommendation: "Usar método de barrera adicional durante y 28 días después del tratamiento",
                    evidence: "WHO MEC 2024, ACOG Practice Bulletin 206 (2023)"
                ))
            }
            
            // Other antibiotics
            let otherAntibiotics = [
                "amoxicillin", "doxycycline", "tetracycline", "ciprofloxacin"
            ]
            
            if otherAntibiotics.contains(medication.name.lowercased()) {
                interactions.append(MedicationInteraction(
                    medication: medication,
                    contraceptive: contraceptive,
                    severity: .minor,
                    description: "Posible reducción leve de eficacia anticonceptiva",
                    recommendation: "Considerar método de barrera adicional durante el tratamiento",
                    evidence: "Cochrane Review 2024"
                ))
            }
        }
        
        // MARK: - Antiepileptics
        if medication.category == .antiepileptics {
            let strongEnzymeInducers = [
                "carbamazepine", "phenytoin", "phenobarbital", "primidone", "topiramate"
            ]
            
            if strongEnzymeInducers.contains(medication.name.lowercased()) {
                interactions.append(MedicationInteraction(
                    medication: medication,
                    contraceptive: contraceptive,
                    severity: .major,
                    description: "Inductores enzimáticos reducen significativamente la eficacia anticonceptiva",
                    recommendation: "Evitar anticonceptivos hormonales. Usar DIU de cobre o métodos de barrera",
                    evidence: "WHO MEC 2024, ACOG Practice Bulletin 206 (2023)"
                ))
            }
            
            let moderateEnzymeInducers = [
                "oxcarbazepine", "eslicarbazepine", "rufinamide"
            ]
            
            if moderateEnzymeInducers.contains(medication.name.lowercased()) {
                interactions.append(MedicationInteraction(
                    medication: medication,
                    contraceptive: contraceptive,
                    severity: .moderate,
                    description: "Posible reducción de eficacia anticonceptiva",
                    recommendation: "Considerar métodos no hormonales o dosis ajustadas",
                    evidence: "WHO MEC 2024"
                ))
            }
        }
        
        // MARK: - Antidepressants
        if medication.category == .antidepressants {
            let ssris = [
                "fluoxetine", "sertraline", "paroxetine", "citalopram", "escitalopram"
            ]
            
            if ssris.contains(medication.name.lowercased()) {
                interactions.append(MedicationInteraction(
                    medication: medication,
                    contraceptive: contraceptive,
                    severity: .minor,
                    description: "Posible interacción menor con anticonceptivos hormonales",
                    recommendation: "Monitorear eficacia y efectos secundarios",
                    evidence: "BMJ 2023"
                ))
            }
        }
        
        // MARK: - Antihypertensives
        if medication.category == .antihypertensives {
            interactions.append(MedicationInteraction(
                medication: medication,
                contraceptive: contraceptive,
                severity: .moderate,
                description: "Anticonceptivos hormonales pueden afectar la presión arterial",
                recommendation: "Monitorear presión arterial regularmente",
                evidence: "WHO MEC 2024"
            ))
        }
        
        // MARK: - Antidiabetics
        if medication.category == .antidiabetics {
            interactions.append(MedicationInteraction(
                medication: medication,
                contraceptive: contraceptive,
                severity: .moderate,
                description: "Anticonceptivos hormonales pueden afectar el control glucémico",
                recommendation: "Monitorear glucosa regularmente y ajustar medicación si es necesario",
                evidence: "WHO MEC 2024"
            ))
        }
        
        // MARK: - Thyroid Medications
        if medication.category == .thyroid {
            interactions.append(MedicationInteraction(
                medication: medication,
                contraceptive: contraceptive,
                severity: .minor,
                description: "Posible alteración en absorción de hormonas tiroideas",
                recommendation: "Separar administración por 4-6 horas",
                evidence: "WHO MEC 2024"
            ))
        }
        
        return interactions
    }
    
    // MARK: - Category-based Evaluation
    private static func evaluateCategoryInteraction(
        category: MedicationCategory,
        contraceptive: TempContraceptiveMethod,
        patientProfile: ComprehensivePatientProfile
    ) -> MedicationInteraction? {
        
        switch category {
        case .antibiotics:
            return MedicationInteraction(
                medication: Medication(name: "Antibióticos", dosage: "", frequency: "", startDate: Date(), prescribedBy: "", reason: "", category: .antibiotics),
                contraceptive: contraceptive,
                severity: .minor,
                description: "Algunos antibióticos pueden reducir la eficacia anticonceptiva",
                recommendation: "Considerar método de barrera adicional durante el tratamiento",
                evidence: "Cochrane Review 2024"
            )
            
        case .antiepileptics:
            return MedicationInteraction(
                medication: Medication(name: "Antiepilépticos", dosage: "", frequency: "", startDate: Date(), prescribedBy: "", reason: "", category: .antiepileptics),
                contraceptive: contraceptive,
                severity: .major,
                description: "Muchos antiepilépticos reducen significativamente la eficacia anticonceptiva",
                recommendation: "Evitar anticonceptivos hormonales. Usar métodos no hormonales",
                evidence: "WHO MEC 2024"
            )
            
        case .antidepressants:
            return MedicationInteraction(
                medication: Medication(name: "Antidepresivos", dosage: "", frequency: "", startDate: Date(), prescribedBy: "", reason: "", category: .antidepressants),
                contraceptive: contraceptive,
                severity: .minor,
                description: "Interacciones menores reportadas con algunos antidepresivos",
                recommendation: "Monitorear eficacia y efectos secundarios",
                evidence: "BMJ 2023"
            )
            
        case .antihypertensives:
            if patientProfile.hypertensionUncontrolled {
                return MedicationInteraction(
                    medication: Medication(name: "Antihipertensivos", dosage: "", frequency: "", startDate: Date(), prescribedBy: "", reason: "", category: .antihypertensives),
                    contraceptive: contraceptive,
                    severity: .moderate,
                    description: "Hipertensión no controlada + anticonceptivos hormonales aumenta riesgo cardiovascular",
                    recommendation: "Evitar anticonceptivos hormonales. Usar métodos no hormonales",
                    evidence: "WHO MEC 2024"
                )
            }
            
        case .antidiabetics:
            if patientProfile.diabetes {
                return MedicationInteraction(
                    medication: Medication(name: "Antidiabéticos", dosage: "", frequency: "", startDate: Date(), prescribedBy: "", reason: "", category: .antidiabetics),
                    contraceptive: contraceptive,
                    severity: .moderate,
                    description: "Diabetes + anticonceptivos hormonales puede afectar control glucémico",
                    recommendation: "Monitorear glucosa regularmente y considerar métodos no hormonales",
                    evidence: "WHO MEC 2024"
                )
            }
            
        default:
            return nil
        }
        
        return nil
    }
    
    // MARK: - Combine Interactions
    private static func combineInteractions(
        knownInteractions: [MedicationInteraction],
        categoryInteraction: MedicationInteraction?,
        medication: Medication,
        contraceptive: TempContraceptiveMethod
    ) -> MedicationInteraction {
        
        // Find the most severe interaction
        var mostSevereInteraction: MedicationInteraction?
        var highestSeverity: InteractionSeverity = .none
        
        // Check known interactions
        for interaction in knownInteractions {
            if interaction.severity.rawValue > highestSeverity.rawValue {
                highestSeverity = interaction.severity
                mostSevereInteraction = interaction
            }
        }
        
        // Check category interaction
        if let categoryInteraction = categoryInteraction {
            if categoryInteraction.severity.rawValue > highestSeverity.rawValue {
                highestSeverity = categoryInteraction.severity
                mostSevereInteraction = categoryInteraction
            }
        }
        
        // Return the most severe interaction or a default one
        if let interaction = mostSevereInteraction {
            return interaction
        } else {
            return MedicationInteraction(
                medication: medication,
                contraceptive: contraceptive,
                severity: .none,
                description: "No se conocen interacciones significativas",
                recommendation: "Continuar con el método anticonceptivo actual",
                evidence: "WHO MEC 2024"
            )
        }
    }
    
    // MARK: - Public Helper Methods
    
    static func getHighRiskMedications() -> [String] {
        return [
            "rifampin", "rifampicin", "rifabutin", "rifapentine",
            "carbamazepine", "phenytoin", "phenobarbital", "primidone", "topiramate",
            "oxcarbazepine", "eslicarbazepine", "rufinamide"
        ]
    }
    
    static func getModerateRiskMedications() -> [String] {
        return [
            "amoxicillin", "doxycycline", "tetracycline", "ciprofloxacin",
            "fluoxetine", "sertraline", "paroxetine", "citalopram", "escitalopram"
        ]
    }
    
    static func getContraindicatedCategories() -> [MedicationCategory] {
        return [.antiepileptics]
    }
    
    static func getRequiresMonitoringCategories() -> [MedicationCategory] {
        return [.antihypertensives, .antidiabetics, .antidepressants]
    }
}
