import SwiftUI
import Charts

struct PanoramicaVIEW: View {
    
    @Environment(DataManager.self) private var dataManager: DataManager
    
    var body: some View {
        NavigationStack {
            ScrollView{
                VStack(spacing: 30) {
                    Group {
                        sezioneStatistiche
                        graficoSpeseNelTempo
                        graficoSpesePerNegozio
                    }
                    .padding()
                    .background(Color.colore1)
                    .cornerRadius(15)
                    
                }
                .padding(.top, 25)
                .padding(.bottom, 60)
                .padding(.horizontal,30)
            }
            
            .toolbarBackground(.colore1, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .navigationTitle("Panoramica")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack{
                        Text("Panoramica")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundStyle(.colore2)
                    }
                }
                ToolbarItem(placement: .topBarTrailing){
                    NavigationLink(destination: StatisticheProdottoVIEW()) {
                        HStack {
                            Text("Prodotto")
                                
                        }
                            .padding(5)
                            .background(.colore4)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                    }
                }
            }
            .background( .colore2)
            .scrollIndicators(.hidden)
        }
    }
    
    
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /************************************************** View di supporto ****************************************/
    
    
    private var sezioneStatistiche: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Statistiche")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(Color.colore4)
            
            HStack(spacing: 15) {
                Statistica(titolo: "Totale Speso", valore: dataManager.spesaTotaleScontrini().formattaPrezzo() + " €", colore: Color.colore4)
                Statistica(titolo: "N° Scontrini", valore: "\(dataManager.scontrini.count)", colore: Color.colore5)
            }
            
            HStack(spacing: 15) {
                Statistica(titolo: "Media per Scontrino", valore: dataManager.spesaMediaPerScontrino().formattaPrezzo() + " €", colore: Color.colore4)
                Statistica(titolo: "N° Prodotti", valore: "\(dataManager.prodotti.count)", colore: Color.colore5)
            }
        }
    }
    
    private var graficoSpeseNelTempo: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Spese Settimanali")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(Color.colore4)
            
            ScrollView(.horizontal, showsIndicators: false) {
                VStack(alignment: .leading) {
                    Chart(spesaSettimanale, id: \.settimana) { spesa in
                        LineMark(
                            x: .value("Settimana", spesa.settimana),
                            y: .value("Spesa", spesa.totale)
                        )
                        .foregroundStyle(Color.colore4)
                        PointMark(
                            x: .value("Settimana", spesa.settimana),
                            y: .value("Spesa", spesa.totale)
                        )
                        .foregroundStyle(Color.colore5)
                        RuleMark(
                            x: .value("Settimana", spesa.settimana)
                        )
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
                        .foregroundStyle(.gray.opacity(0.5))
                    }
                    .frame(width: max(UIScreen.main.bounds.width - 40, CGFloat(spesaSettimanale.count) * 100))
                    .frame(height: 220)
                    .chartXAxis {
                        AxisMarks(values: .automatic(desiredCount: spesaSettimanale.count)) { value in
                            if let settimana = value.as(String.self) {
                                AxisValueLabel {
                                    Text(settimana)
                                        .font(.caption)
                                        .fixedSize()
                                        .foregroundStyle(Color.colore2)
                                }
                            }
                            AxisTick()
                            AxisGridLine()
                        }
                    }
                    .chartYAxis {
                        AxisMarks(position: .leading) { value in
                            AxisValueLabel {
                                if let intValue = value.as(Int.self) {
                                    Text("\(intValue)")
                                        .font(.caption)
                                        .foregroundStyle(Color.colore2)
                                }
                            }
                            AxisTick()
                            AxisGridLine()
                                .foregroundStyle(Color.colore2)
                        }
                        AxisMarks(position: .trailing) { value in
                            AxisValueLabel {
                                if let intValue = value.as(Int.self) {
                                    Text("\(intValue)")
                                        .font(.caption)
                                        .foregroundStyle(Color.colore2)
                                }
                            }
                        }
                    }
                    .chartYScale(domain: .automatic(includesZero: true))
                    .padding(.top, 10)
                    .padding(.bottom, 20)
                    .chartLegend(.hidden)
                    
                    // legenda personalizzata
                    HStack(spacing: 20) {
                        HStack {
                            Circle()
                                .fill(.colore4)
                                .frame(width: 10, height: 10)
                            Text("Spesa")
                                .font(.caption)
                                .foregroundColor(.white)
                        }
                        HStack {
                            Circle()
                                .fill(.colore5)
                                .frame(width: 10, height: 10)
                            Text("Importo Speso")
                                .font(.caption)
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.top, 10)
                }
            }
        }
    }
    
    private var graficoSpesePerNegozio: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Spese per Negozio")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(Color.colore4)
            
            Chart(dataManager.spesaPerNegozio(), id: \.negozio) { spesa in
                SectorMark(
                    angle: .value("Spesa", spesa.totale),
                    innerRadius: .ratio(0.6),
                    angularInset: 1.5
                )
                .foregroundStyle(by: .value("Negozio", spesa.negozio))
            }
            .frame(height: 200)
            .chartLegend(.hidden)
            .chartForegroundStyleScale([
                "Sole365": Color.colore4,
                "Conad": Color.colore5,
                "Qui Discount": Color.colore3,
            ])
            
            // legenda personalizzata
            HStack {
                ForEach(dataManager.spesaPerNegozio(), id: \.negozio) { spesa in
                    HStack {
                        Circle()
                            .fill(colorePerNegozio(spesa.negozio))
                            .frame(width: 10, height: 10)
                        Text(spesa.negozio)
                            .font(.caption)
                            .foregroundColor(.white)
                    }
                }
            }
            .padding(.top, 10)
        }
    }
    
    private func colorePerNegozio(_ negozio: String) -> Color {
        switch negozio {
        case "Sole365": return Color.colore4
        case "Conad": return Color.colore5
        case "Qui Discount": return Color.colore3
        default: return .gray
        }
    }
    
    
    
    private var spesaSettimanale: [(settimana: String, totale: Double)] {
        let calendar = Calendar.current
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd/MM"
        
        let dataCorrente = Date()
        let dataIniziale = calendar.date(byAdding: .year, value: -1, to: dataCorrente)!
        
        let scontriniUltimoAnno = dataManager.scontrini.filter { $0.data >= dataIniziale && $0.data <= dataCorrente }
        
        let scontriniRaggruppati = Dictionary(grouping: scontriniUltimoAnno) { scontrino in
            let componenti = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: scontrino.data)
            return calendar.date(from: componenti)!
        }
        
        let risultato = scontriniRaggruppati.map { (inizioSettimana, scontrini) in
            let fineSettimana = calendar.date(byAdding: .day, value: 6, to: inizioSettimana)!
            let settimana = "\(dateFormatter.string(from: inizioSettimana))-\(dateFormatter.string(from: fineSettimana))"
            let totale = scontrini.reduce(0) { $0 + dataManager.calcolaTotaleScontrino(scontrino: $1) }
            return (settimana: settimana, totale: totale, date: inizioSettimana)
        }
        
        let risultatoOrdinato = risultato
            .sorted { $0.date > $1.date }
            .prefix(52)
            .reversed()
        
        return risultatoOrdinato.map { (settimana: $0.settimana, totale: $0.totale) }
    }
    
}

/****************************************************************************************************************/
/****************************************************************************************************************/
/****************************************************************************************************************/
/************************************************** Struct di supporto ****************************************/

struct Statistica: View {
    
    let titolo: String
    let valore: String
    let colore: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(titolo)
                .font(.caption)
                .foregroundStyle(Color.colore1)
            HStack{
                Text(valore)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(colore)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(Color.colore2)
        .cornerRadius(10)
        .shadow(color: Color.colore1.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

