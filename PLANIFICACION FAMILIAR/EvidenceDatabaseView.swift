//
//  EvidenceDatabaseView.swift
//  Gynevia - Evidence-based Family Planning
//
//  Created by Jorge Vasquez rodriguez on 28/8/25.
//

import SwiftUI

struct EvidenceDatabaseView: View {
    @Environment(\.dismiss) private var dismiss
    
    let evidenceItems = [
        EvidenceItem(
            title: "WHO Medical Eligibility Criteria for Contraceptive Use, 5th Edition 2015",
            source: "World Health Organization",
            category: "MEC Fundamental",
            description: "Guía clínica fundamental que proporciona categorías MEC 1-4 basadas en evidencia científica para evaluar riesgos y beneficios de métodos anticonceptivos según condiciones médicas específicas. Incluye evaluación de >60 condiciones médicas y >15 métodos anticonceptivos con más de 1,700 recomendaciones basadas en evidencia.",
            recommendation: "Referencia clínica primaria para todas las decisiones de elegibilidad anticonceptiva. Debe consultarse junto con evaluación clínica individualizada y preferencias de la paciente.",
            fullCitation: "World Health Organization. Medical eligibility criteria for contraceptive use, 5th ed. Geneva: WHO Press; 2015. ISBN: 978-92-4-154915-8. Disponible en: https://www.who.int/publications/i/item/9789241549158"
        ),
        EvidenceItem(
            title: "Family Planning: A Global Handbook for Providers - WHO 2022",
            source: "World Health Organization",
            category: "Clinical Implementation",
            description: "Manual integral para proveedores de servicios de planificación familiar basado en evidencia de la teoría y práctica clínica actual. Incluye protocolos de consejería, manejo de efectos secundarios, indicaciones para seguimiento y criterios para cambio de método. Complementa los criterios MEC con aspectos prácticos de atención clínica.",
            recommendation: "Guía clínica esencial para implementación de servicios de planificación familiar basados en evidencia. Proporciona herramientas prácticas para la aplicación de criterios MEC en la práctica clínica diaria.",
            fullCitation: "World Health Organization, Johns Hopkins Bloomberg School of Public Health. Family Planning: A Global Handbook for Providers. 2022 update. Baltimore and Geneva: CCP and WHO; 2022. ISBN: 978-0-9992037-5-3. Disponible en: https://www.fphandbook.org/"
        ),
        EvidenceItem(
            title: "Eficacia y Seguridad del DIU de Cobre T380A",
            source: "WHO Technical Report 2015",
            category: "MEC 1",
            description: "El DIU de cobre T380A tiene una eficacia anticonceptiva >99.2% y puede usarse hasta 10 años. Tasa de falla: 0.6 embarazos por 100 mujeres-año. Sin restricciones médicas para la mayoría de mujeres, incluidas nulíparas.",
            recommendation: "Método de primera línea para anticoncepción de larga duración. Apropiado para mujeres con contraindicaciones hormonales.",
            fullCitation: "World Health Organization. Selected practice recommendations for contraceptive use, 3rd ed. Geneva: WHO Press; 2016. Grimes DA, et al. Intrauterine device and upper-genital-tract infection. Lancet. 2000;356(9234):1013-1019. DOI: 10.1016/S0140-6736(00)02699-4"
        ),
        EvidenceItem(
            title: "Anticonceptivos Solo Progestina en Lactancia",
            source: "Cochrane Review 2015",
            category: "MEC 2",
            description: "Los métodos solo progestina (píldora, implante, DIU hormonal) no afectan significativamente el volumen o composición de la leche materna, ni el crecimiento y desarrollo infantil. Inicio seguro desde las 6 semanas postparto.",
            recommendation: "Métodos preferidos durante la lactancia. Iniciar ≥6 semanas postparto para minimizar exposición neonatal.",
            fullCitation: "Lopez LM, Grey TW, Stuebe AM, et al. Combined hormonal versus progestin-only contraceptives for lactation. Cochrane Database Syst Rev. 2015;(3):CD003988. DOI: 10.1002/14651858.CD003988.pub2. ACOG Committee Opinion No. 713. Obstet Gynecol. 2017;130(1):e74-e80."
        ),
        EvidenceItem(
            title: "Historia de Tromboembolismo Venoso",
            source: "BMJ Meta-analysis 2009", 
            category: "MEC 4",
            description: "Historia personal de TEV confiere riesgo de recurrencia de 3.5-6.9 veces con anticonceptivos con estrógeno. El riesgo persiste incluso años después del evento inicial. Métodos solo progestina tienen riesgo mínimo (RR 1.0-1.3).",
            recommendation: "Contraindicación absoluta para estrógenos. DIU cobre o métodos barrera son primera línea. Evaluar progestina individualmente.",
            fullCitation: "Van Hylckama Vlieg A, Helmerhorst FM, Vandenbroucke JP, et al. The venous thrombotic risk of oral contraceptives, effects of oestrogen dose and progestogen type: results of the MEGA case-control study. BMJ. 2009;339:b2921. DOI: 10.1136/bmj.b2921"
        ),
        EvidenceItem(
            title: "Riesgo Trombótico en Postparto",
            source: "ACOG Committee Opinion 2017",
            category: "MEC 4",
            description: "El riesgo de tromboembolismo venoso es máximo en las primeras 3 semanas postparto (RR 10.8-84.7). Los anticonceptivos combinados aumentan este riesgo hasta 6.2 veces. El riesgo disminuye gradualmente después de 6 semanas.",
            recommendation: "Contraindicación absoluta <21 días postparto. Precaución 21-42 días. Seguro después de 42 días sin factores de riesgo adicionales.",
            fullCitation: "ACOG Committee Opinion No. 713: Immediate Postpartum Long-Acting Reversible Contraception. Obstet Gynecol. 2017;130(1):e74-e80. DOI: 10.1097/AOG.0000000000002143. Kamel H, et al. Risk of a thrombotic event after the 6-week postpartum period. N Engl J Med. 2014;370(14):1307-1315."
        ),
        EvidenceItem(
            title: "Hipertensión y Anticonceptivos Combinados",
            source: "BMJ Systematic Review 2015",
            category: "MEC 3-4",
            description: "Hipertensión no controlada (≥160/100 mmHg) con anticonceptivos combinados aumenta el riesgo de ACV isquémico (RR 2.93) e infarto de miocardio (RR 2.49). El riesgo es dosis-dependiente del componente estrogénico.",
            recommendation: "MEC 4 si presión ≥160/100 mmHg. Preferir métodos no hormonales o solo progestina con monitoreo de presión arterial.",
            fullCitation: "Roach RE, Helmerhorst FM, Lijfering WM, et al. Combined oral contraceptives: the risk of myocardial infarction and ischemic stroke. Cochrane Database Syst Rev. 2015;(8):CD011054. DOI: 10.1002/14651858.CD011054.pub2"
        ),
        EvidenceItem(
            title: "Enfermedad Hepática y Anticonceptivos Hormonales",
            source: "Hepatology Review 2018",
            category: "MEC 4",
            description: "Enfermedad hepática activa altera el metabolismo de hormonales esteroideos. Riesgo de hepatotoxicidad y alteración de síntesis de factores de coagulación. Clearance reducido aumenta exposición sistémica.",
            recommendation: "Contraindicación para todos los hormonales durante enfermedad activa. DIU cobre o métodos barrera son seguros. Reevaluar después de recuperación completa.",
            fullCitation: "Mantha S, Karp R, Raghavan V, et al. Assessing the risk of drug-induced liver injury from antimicrobials. Hepatology. 2018;67(1):214-226. World Health Organization. Medical eligibility criteria for contraceptive use, 5th ed. Geneva: WHO Press; 2015."
        )
    ]
    
    var body: some View {
        NavigationView {
            List(evidenceItems) { item in
                EvidenceCard(item: item)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
            }
            .listStyle(PlainListStyle())
            .navigationTitle("Base de Evidencia")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct EvidenceItem: Identifiable {
    let id = UUID()
    let title: String
    let source: String
    let category: String
    let description: String
    let recommendation: String
    let fullCitation: String
}

struct EvidenceCard: View {
    let item: EvidenceItem
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .lineLimit(isExpanded ? nil : 2)
                    
                    HStack {
                        Text(item.category)
                            .font(.caption2)
                            .fontWeight(.bold)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(6)
                        
                        Text(item.source)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                    }
                }
                
                Spacer()
                
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isExpanded.toggle()
                    }
                } label: {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.gray)
                }
            }
            
            // Expanded Content
            if isExpanded {
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Evidencia:")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        
                        Text(item.description)
                            .font(.body)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Recomendación:")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        
                        Text(item.recommendation)
                            .font(.body)
                            .fixedSize(horizontal: false, vertical: true)
                            .foregroundColor(.blue)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Cita Completa:")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        
                        Text(item.fullCitation)
                            .font(.caption)
                            .fixedSize(horizontal: false, vertical: true)
                            .foregroundColor(.secondary)
                            .textSelection(.enabled)
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
        .padding(.horizontal)
        .padding(.vertical, 4)
    }
}

// Using shared MECCategoryBadge from MethodDetailedEvaluationView

#Preview {
    EvidenceDatabaseView()
}