//
//  MECDataModels.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//  Based on WHO Medical Eligibility Criteria for Contraceptive Use, 5th Edition 2015
//

import Foundation
import SwiftData
import SwiftUI

// MARK: - WHO MEC Medical Conditions
enum WHOMedicalCondition: String, CaseIterable, Codable {
    // Cardiovascular Conditions
    case hypertensionControlled = "hypertension_controlled"
    case hypertensionUncontrolled = "hypertension_uncontrolled" 
    case hypertensionVascular = "hypertension_vascular"
    case venousThromboembolicDisorders = "vte_disorders"
    case knownThrombogenicMutations = "thrombogenic_mutations"
    case ischemicHeartDisease = "ischemic_heart_disease"
    case cerebrovascularDisease = "cerebrovascular_disease"
    case valvularHeartDisease = "valvular_heart_disease"
    case cardiomyopathy = "cardiomyopathy"
    case atrialFibrillation = "atrial_fibrillation"
    
    // Neurological Conditions  
    case migraineWithoutAura = "migraine_without_aura"
    case migraineWithAura = "migraine_with_aura"
    case epilepsy = "epilepsy"
    
    // Reproductive Tract Conditions
    case vaginalBleeding = "vaginal_bleeding"
    case endometriosis = "endometriosis"
    case benignOvarianTumors = "benign_ovarian_tumors"
    case severeDismenorrhea = "severe_dysmenorrhea"
    case gestationalTrophoblasticDisease = "gtd"
    case cervicalCancer = "cervical_cancer"
    case endometrialCancer = "endometrial_cancer"
    case ovarianCancer = "ovarian_cancer"
    case uterineFibroids = "uterine_fibroids"
    case anatomicalAbnormalities = "anatomical_abnormalities"
    case pelvicInflammatoryDisease = "pid"
    case sexuallyTransmittedInfections = "sti"
    case vaginitisWithoutPurulentCervicitis = "vaginitis"
    case cervicalIntraepithelialNeoplasia = "cin"
    
    // Endocrine Conditions
    case diabetesMellitusType1 = "diabetes_type1"
    case diabetesMellitusType2 = "diabetes_type2"
    case diabetesVascularDisease = "diabetes_vascular"
    case diabetesNeuropathy = "diabetes_neuropathy"
    case diabetesRetinopathy = "diabetes_retinopathy"
    case diabetesNephropathy = "diabetes_nephropathy"
    case thyroidDisorders = "thyroid_disorders"
    
    // Gastrointestinal Conditions
    case inflammatoryBowelDisease = "ibd"
    case gallbladderDisease = "gallbladder_disease"
    case viralHepatitis = "viral_hepatitis"
    case cirrhosis = "cirrhosis"
    case liverTumors = "liver_tumors"
    
    // Anemias
    case ironDeficiencyAnemia = "iron_deficiency_anemia"
    case thalassemia = "thalassemia"
    case sickleCellDisease = "sickle_cell_disease"
    
    // Infectious and Parasitic Diseases
    case hiv = "hiv"
    case malaria = "malaria"
    case schistosomiasis = "schistosomiasis"
    case tuberculosis = "tuberculosis"
    
    // Malignancies
    case breastCancerCurrent = "breast_cancer_current"
    case breastCancerPast = "breast_cancer_past"
    case breastCancerFamily = "breast_cancer_family"
    case breastCancerGene = "breast_cancer_gene"
    case cervicalCancerWaitingTreatment = "cervical_cancer_waiting"
    
    // Mental Health Disorders
    case depressiveDisorders = "depressive_disorders"
    
    // Drug Interactions
    case antiretroviralTherapy = "antiretroviral_therapy"
    case anticonvulsantTherapy = "anticonvulsant_therapy"
    case antimicrobialTherapy = "antimicrobial_therapy"
    
    // Age and Reproductive History
    case menarche = "menarche"
    case adolescence = "adolescence"
    case age35Plus = "age_35_plus"
    case perimenopause = "perimenopause"
    
    // Pregnancy Related
    case postpartumBreastfeeding = "postpartum_breastfeeding"
    case postpartumNonBreastfeeding = "postpartum_non_breastfeeding"
    case postAbortion = "post_abortion"
    case pastEctopicPregnancy = "past_ectopic_pregnancy"
    case historyGestationalDiabetes = "history_gestational_diabetes"
    
    // Lifestyle and Social
    case smoking = "smoking"
    case obesity = "obesity"
    case underweight = "underweight"
    case alcoholism = "alcoholism"
    case substanceUse = "substance_use"
    
    var displayName: String {
        switch self {
        case .hypertensionControlled: return "Hipertensión controlada (<160/100 mmHg)"
        case .hypertensionUncontrolled: return "Hipertensión no controlada (≥160/100 mmHg)"
        case .hypertensionVascular: return "Hipertensión con enfermedad vascular"
        case .venousThromboembolicDisorders: return "Historia de tromboembolismo venoso"
        case .knownThrombogenicMutations: return "Mutaciones trombogénicas conocidas"
        case .ischemicHeartDisease: return "Cardiopatía isquémica"
        case .cerebrovascularDisease: return "Enfermedad cerebrovascular"
        case .valvularHeartDisease: return "Enfermedad valvular cardíaca"
        case .cardiomyopathy: return "Cardiomiopatía"
        case .atrialFibrillation: return "Fibrilación auricular"
        case .migraineWithoutAura: return "Migraña sin aura"
        case .migraineWithAura: return "Migraña con aura"
        case .epilepsy: return "Epilepsia"
        case .vaginalBleeding: return "Sangrado vaginal inexplicado"
        case .endometriosis: return "Endometriosis"
        case .benignOvarianTumors: return "Tumores ováricos benignos"
        case .severeDismenorrhea: return "Dismenorrea severa"
        case .gestationalTrophoblasticDisease: return "Enfermedad trofoblástica gestacional"
        case .cervicalCancer: return "Cáncer cervical"
        case .endometrialCancer: return "Cáncer endometrial"
        case .ovarianCancer: return "Cáncer ovárico"
        case .uterineFibroids: return "Miomas uterinos"
        case .anatomicalAbnormalities: return "Anomalías anatómicas"
        case .pelvicInflammatoryDisease: return "Enfermedad inflamatoria pélvica"
        case .sexuallyTransmittedInfections: return "Infecciones de transmisión sexual"
        case .vaginitisWithoutPurulentCervicitis: return "Vaginitis sin cervicitis purulenta"
        case .cervicalIntraepithelialNeoplasia: return "Neoplasia intraepitelial cervical"
        case .diabetesMellitusType1: return "Diabetes mellitus tipo 1"
        case .diabetesMellitusType2: return "Diabetes mellitus tipo 2"
        case .diabetesVascularDisease: return "Diabetes con enfermedad vascular"
        case .diabetesNeuropathy: return "Diabetes con neuropatía"
        case .diabetesRetinopathy: return "Diabetes con retinopatía"
        case .diabetesNephropathy: return "Diabetes con nefropatía"
        case .thyroidDisorders: return "Trastornos tiroideos"
        case .inflammatoryBowelDisease: return "Enfermedad inflamatoria intestinal"
        case .gallbladderDisease: return "Enfermedad de la vesícula biliar"
        case .viralHepatitis: return "Hepatitis viral"
        case .cirrhosis: return "Cirrosis"
        case .liverTumors: return "Tumores hepáticos"
        case .ironDeficiencyAnemia: return "Anemia ferropénica"
        case .thalassemia: return "Talasemia"
        case .sickleCellDisease: return "Enfermedad de células falciformes"
        case .hiv: return "VIH/SIDA"
        case .malaria: return "Malaria"
        case .schistosomiasis: return "Esquistosomiasis"
        case .tuberculosis: return "Tuberculosis"
        case .breastCancerCurrent: return "Cáncer de mama actual"
        case .breastCancerPast: return "Historia de cáncer de mama"
        case .breastCancerFamily: return "Historia familiar de cáncer de mama"
        case .breastCancerGene: return "Genes BRCA1/BRCA2"
        case .cervicalCancerWaitingTreatment: return "Cáncer cervical esperando tratamiento"
        case .depressiveDisorders: return "Trastornos depresivos"
        case .antiretroviralTherapy: return "Terapia antirretroviral"
        case .anticonvulsantTherapy: return "Terapia anticonvulsivante"
        case .antimicrobialTherapy: return "Terapia antimicrobiana"
        case .menarche: return "Menarquia"
        case .adolescence: return "Adolescencia"
        case .age35Plus: return "Edad ≥35 años"
        case .perimenopause: return "Perimenopausia"
        case .postpartumBreastfeeding: return "Postparto con lactancia"
        case .postpartumNonBreastfeeding: return "Postparto sin lactancia"
        case .postAbortion: return "Post-aborto"
        case .pastEctopicPregnancy: return "Historia de embarazo ectópico"
        case .historyGestationalDiabetes: return "Historia de diabetes gestacional"
        case .smoking: return "Tabaquismo"
        case .obesity: return "Obesidad (IMC ≥30)"
        case .underweight: return "Bajo peso (IMC <18.5)"
        case .alcoholism: return "Alcoholismo"
        case .substanceUse: return "Uso de sustancias"
        }
    }
    
    var mecCategory: MECCategory {
        // This returns the most restrictive category for combined hormonal contraceptives
        // Individual methods will have specific evaluations
        switch self {
        case .hypertensionUncontrolled, .hypertensionVascular, .venousThromboembolicDisorders,
             .ischemicHeartDisease, .cerebrovascularDisease, .migraineWithAura,
             .breastCancerCurrent, .cervicalCancer, .endometrialCancer, .ovarianCancer,
             .liverTumors, .cirrhosis:
            return .category4
            
        case .hypertensionControlled, .knownThrombogenicMutations, .valvularHeartDisease,
             .diabetesVascularDisease, .breastCancerPast, .gallbladderDisease,
             .viralHepatitis:
            return .category3
            
        case .migraineWithoutAura, .epilepsy, .endometriosis, .uterineFibroids,
             .diabetesMellitusType1, .diabetesMellitusType2, .age35Plus,
             .smoking, .obesity:
            return .category2
            
        default:
            return .category1
        }
    }
}

// MARK: - MEC Categories
enum MECCategory: Int, CaseIterable, Codable {
    case category1 = 1
    case category2 = 2
    case category3 = 3
    case category4 = 4
    
    var displayName: String {
        switch self {
        case .category1: return "MEC 1 - Sin restricciones"
        case .category2: return "MEC 2 - Ventajas superan riesgos"
        case .category3: return "MEC 3 - Riesgos superan ventajas"
        case .category4: return "MEC 4 - Riesgo inaceptable"
        }
    }
}

// MARK: - Contraceptive Methods
enum ContraceptiveMethod: String, CaseIterable, Codable {
    // Combined Hormonal Contraceptives
    case coc_1stGen = "coc_1st_generation"
    case coc_2ndGen = "coc_2nd_generation"
    case coc_3rdGen = "coc_3rd_generation"
    case coc_4thGen = "coc_4th_generation"
    case patch = "contraceptive_patch"
    case ring = "vaginal_ring"
    
    // Progestin-only Methods
    case pop = "progestin_only_pill"
    case implant = "subdermal_implant"
    case dmpa = "depot_medroxyprogesterone"
    case lngIUD = "lng_iud"
    
    // Non-hormonal Methods
    case cuIUD = "copper_iud"
    case condom = "male_condom"
    case femaleCondom = "female_condom"
    case diaphragm = "diaphragm"
    case spermicide = "spermicide"
    
    // Permanent Methods
    case tubalLigation = "tubal_ligation"
    case vasectomy = "vasectomy"
    
    var displayName: String {
        switch self {
        case .coc_1stGen: return "Anticonceptivos orales combinados (1ª gen)"
        case .coc_2ndGen: return "Anticonceptivos orales combinados (2ª gen)"
        case .coc_3rdGen: return "Anticonceptivos orales combinados (3ª gen)"
        case .coc_4thGen: return "Anticonceptivos orales combinados (4ª gen)"
        case .patch: return "Parche anticonceptivo"
        case .ring: return "Anillo vaginal"
        case .pop: return "Píldora solo progestina"
        case .implant: return "Implante subdérmico"
        case .dmpa: return "Inyección de depósito (DMPA)"
        case .lngIUD: return "DIU liberador de levonorgestrel"
        case .cuIUD: return "DIU de cobre"
        case .condom: return "Condón masculino"
        case .femaleCondom: return "Condón femenino"
        case .diaphragm: return "Diafragma"
        case .spermicide: return "Espermicida"
        case .tubalLigation: return "Ligadura tubárica"
        case .vasectomy: return "Vasectomía"
        }
    }
    
    var category: ContraceptiveMethodCategory {
        switch self {
        case .coc_1stGen, .coc_2ndGen, .coc_3rdGen, .coc_4thGen, .patch, .ring:
            return .combinedHormonal
        case .pop, .implant, .dmpa, .lngIUD:
            return .progestinOnly
        case .cuIUD, .condom, .femaleCondom, .diaphragm, .spermicide:
            return .nonHormonal
        case .tubalLigation, .vasectomy:
            return .permanent
        }
    }
    
    var containsEstrogen: Bool {
        switch self {
        case .coc_1stGen, .coc_2ndGen, .coc_3rdGen, .coc_4thGen, .patch, .ring:
            return true
        default:
            return false
        }
    }
    
    var efficacy: String {
        switch self {
        case .coc_1stGen, .coc_2ndGen, .coc_3rdGen, .coc_4thGen, .patch, .ring, .implant, .lngIUD, .cuIUD:
            return ">99%"
        case .pop, .dmpa:
            return "94-99%"
        case .condom:
            return "82-98%"
        case .femaleCondom:
            return "79-95%"
        case .diaphragm:
            return "88-94%"
        case .spermicide:
            return "72-82%"
        case .tubalLigation, .vasectomy:
            return ">99%"
        }
    }
    
    var duration: String {
        switch self {
        case .coc_1stGen, .coc_2ndGen, .coc_3rdGen, .coc_4thGen, .pop:
            return "Diaria"
        case .patch:
            return "Semanal"
        case .ring:
            return "Mensual"
        case .dmpa:
            return "3 meses"
        case .implant:
            return "3 años"
        case .lngIUD:
            return "5 años"
        case .cuIUD:
            return "10-12 años"
        case .condom, .femaleCondom, .diaphragm, .spermicide:
            return "Por uso"
        case .tubalLigation, .vasectomy:
            return "Permanente"
        }
    }
    
    var isReversible: Bool {
        switch self {
        case .tubalLigation, .vasectomy:
            return false
        default:
            return true
        }
    }
}

// MARK: - Contraceptive Method Categories
enum ContraceptiveMethodCategory: String, CaseIterable, Codable {
    case combinedHormonal = "combined_hormonal"
    case progestinOnly = "progestin_only"
    case nonHormonal = "non_hormonal"
    case permanent = "permanent"
    
    var displayName: String {
        switch self {
        case .combinedHormonal: return "Hormonales combinados"
        case .progestinOnly: return "Solo progestina"
        case .nonHormonal: return "No hormonales"
        case .permanent: return "Permanentes"
        }
    }
}

// MARK: - Citation and Evidence Models
enum EvidenceLevel: String, CaseIterable, Codable {
    case high = "high"
    case moderate = "moderate"
    case low = "low"
    case veryLow = "very_low"
}

enum CitationSource: String, CaseIterable, Codable {
    case who = "WHO"
    case cdc = "CDC"
    case fsrh = "FSRH"
    case nejm = "NEJM"
    case bmj = "BMJ"
    case cochrane = "Cochrane"
    case other = "Other"
}

struct Citation: Codable, Hashable, Identifiable {
    let id = UUID()
    let title: String
    let authors: String
    let journal: String
    let year: String
    let volume: String
    let pages: String
    let doi: String
    let pmid: String
    let url: String
    let evidenceLevel: EvidenceLevel
    let source: CitationSource
}

// MARK: - MEC Decision Result
struct MECDecisionResult: Identifiable, Codable {
    let id = UUID()
    let method: ContraceptiveMethod
    let mec: MECCategory
    let reasons: [String]
    let citations: [Citation]
    let contraindications: [String]
    let precautions: [String]
    let supportingConditions: [String]
    let evaluationDate: Date
    
    init(method: ContraceptiveMethod, mec: MECCategory, reasons: [String], citations: [Citation], 
         contraindications: [String], precautions: [String], 
         supportingConditions: [String]) {
        self.method = method
        self.mec = mec
        self.reasons = reasons
        self.citations = citations
        self.contraindications = contraindications
        self.precautions = precautions
        self.supportingConditions = supportingConditions
        self.evaluationDate = Date()
    }
}

// MARK: - Stored MEC Evaluation Result
// Note: MECEvaluationResult is defined in SimplePatientModel.swift to avoid conflicts

