//
//  WHOMECMappings.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//  Based on WHO Medical Eligibility Criteria for Contraceptive Use, 5th Edition 2015
//

import Foundation

// MARK: - WHO MEC Mappings and Evaluation Functions
// This file contains WHO MEC evaluation logic and mappings
// All type definitions are in MECDataModels.swift to avoid duplicates

// WHO MEC Evaluation Functions will be implemented here
// This includes matrix evaluations, condition mappings, and decision algorithms

// MARK: - WHO MEC Evaluation Helper Functions
struct WHOMECEvaluator {
    
    /// Basic evaluation method that returns default MEC 1 category
    /// TODO: Implement comprehensive WHO MEC matrix evaluation
    static func evaluateMethod(_ method: String, for conditions: [String]) -> Int {
        // Placeholder implementation - always returns MEC 1 (safe)
        return 1
    }
    
    /// Gets basic contraindications for common scenarios
    static func getBasicContraindications(for conditions: [String]) -> [String] {
        var contraindications: [String] = []
        
        // Basic contraindication logic placeholder
        if conditions.contains("hypertension_uncontrolled") {
            contraindications.append("Combined hormonal methods contraindicated")
        }
        
        if conditions.contains("migraine_with_aura") {
            contraindications.append("Estrogen-containing methods contraindicated")
        }
        
        return contraindications
    }
}