import SwiftUI
import Charts

struct StatisticheProdottoVIEW: View {
    
    @Environment(DataManager.self) private var dataManager: DataManager
    
    @State private var prodotto: Prodotto?
    @State private var testoRicerca: String
    @State private var negozioSelezionato: Negozio?
    
    @State private var mostraSuggerimenti = false

    
    private var nessunProdotto = "Seleziona un prodotto per visualizzare le statistiche"
    
    
    var prodottiFiltrati: [Prodotto] {
        var prodotti = dataManager.prodotti
        
        if !testoRicerca.isEmpty {
            prodotti = prodotti.filter { $0.nome.lowercased().contains(testoRicerca.lowercased()) }
        }
        return prodotti
    }
    
    init(prodotto: Binding<Prodotto>) {
        self._prodotto = State(initialValue: .some(prodotto.wrappedValue))
        self._testoRicerca = State(initialValue:  prodotto.wrappedValue.nome.lowercased())
    }
    
    init() {
        self._testoRicerca = State(initialValue: "")
    }
    
    private var scontriniProdotto: [Scontrino] {
        if let prodotto = prodotto {
            return dataManager.scontriniConProdotto(prodotto: prodotto)
                .filter { negozioSelezionato == nil || $0.negozio == negozioSelezionato }
        } else {
            return []
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Group {
                    barraRicerca
                }
                .padding()
                .background(.colore1)
                
                ScrollView {
                    VStack(spacing: 30) {
                        if let prodotto = prodotto {
                            HStack {
                                Spacer()
                                Text(prodotto.nome)
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundStyle(Color.colore1)
                                Spacer()
                            }
                        }
                        
                        Group {
                            sezioneStatisticheProdotto
                            sezionePrezziProdotto
                        }
                        .padding()
                        .background(Color.colore1)
                        .cornerRadius(15)
                    }
                    .padding(.top, 25)
                    .padding(.bottom, 60)
                    .padding(.horizontal, 30)
                }
                .scrollIndicators(.hidden)
                .scrollContentBackground(.hidden)
            }
            .onTapGesture {
                mostraSuggerimenti = false
            }
            .background(.colore2)
            .navigationTitle("Statistiche prodotti")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack {
                        Text("Statistiche prodotti")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundStyle(.colore2)
                    }
                }
            }
        }
    }
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /************************************************** View di supporto ****************************************/
    
    private var barraRicerca: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.gray)
                
                TextField("Cerca prodotto", text: $testoRicerca)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .onChange(of: testoRicerca) {_, nuovoValore in
                        if let p = dataManager.prodottoEsistente(nome: nuovoValore, escludi: nil) {
                            prodotto = DataManager.getElementByUUID(arr: dataManager.prodotti, id: p) as? Prodotto
                            mostraSuggerimenti = false
                        } else {
                            prodotto = nil
                            mostraSuggerimenti = !nuovoValore.isEmpty
                        }
                    }
                    .onTapGesture {
                        mostraSuggerimenti = true
                    }
                
                if !testoRicerca.isEmpty {
                    Button(action: {
                        testoRicerca.removeAll()
                        prodotto = nil
                        mostraSuggerimenti = false
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                    .transition(.opacity)
                    .animation(.default, value: testoRicerca)
                }
            }
            
            ZStack{
                HStack {
                    Spacer()
                    
                    Picker("Seleziona Negozio", selection: $negozioSelezionato) {
                        Text("Tutti i negozi").tag(nil as Negozio?)
                        ForEach(Negozio.allCases, id: \.self) { negozio in
                            Text(negozio.rawValue).tag(negozio as Negozio?)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    .padding(.top, 10)
                    
                    Spacer()
                }
                
                if mostraSuggerimenti {
                    suggerimenti
                        .transition(.opacity)
                        .animation(.default, value: mostraSuggerimenti)
                }
                
            }
        }
        .background(.colore1)
    }
    
    private var suggerimenti: some View {
        VStack {
            if prodottiFiltrati.isEmpty {
                HStack{
                    Spacer()
                    Text("Nessun prodotto trovato")
                        .foregroundColor(.gray)
                        .padding(10)
                    Spacer()
                }
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading) {
                            ForEach(prodottiFiltrati, id: \.id) { p in
                                Text(p.nome)
                                    .lineLimit(1)
                                    .padding(.vertical, 7)
                                    .padding(.horizontal, 12)
                                    .onTapGesture {
                                        testoRicerca = p.nome
                                        prodotto = p
                                        mostraSuggerimenti = false
                                    }
                            }
                              
                        
                    }
                }
                .frame(maxHeight: prodottiFiltrati.count > 4 ? 200 : CGFloat(prodottiFiltrati.count) * 40)
            }
        }
        .background(Color.white)
        .cornerRadius(8)
        .shadow(radius: 5)
        .padding(.top, 5)
    }
    
    private var sezioneStatisticheProdotto: some View {
        VStack(alignment: .leading) {
            Text("Statistiche")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(Color.colore4)
            
            if let prodotto = prodotto {
                HStack {
                    StatisticaView(titolo: "Totale Acquisti", valore: "\(dataManager.numeroTotaleAcquisti(prodotto: prodotto, scontriniDaUsare: scontriniProdotto))")
                    StatisticaView(titolo: "N° Scontrini", valore: "\(scontriniProdotto.count)")
                }
                HStack {
                    StatisticaView(titolo: "Miglior prezzo ", valore: dataManager.migliorPrezzoProdottoString(prodotto: prodotto, scontriniDaUsare: scontriniProdotto))
                    StatisticaView(titolo: "Ultimo prezzo", valore: dataManager.ultimoPrezzoProdottoString(prodotto: prodotto, scontriniDaUsare: scontriniProdotto))
                    StatisticaView(titolo: "Prezzo medio", valore: dataManager.prezzoMedioProdotto(prodotto: prodotto, scontriniDaUsare: scontriniProdotto))
                }
            } else {
                Text(nessunProdotto)
                    .foregroundColor(.white)
                    .padding(.horizontal, 30)
                    .frame(height: 100)
                    .frame(maxWidth: .infinity)
                    .background(Color.colore1.opacity(0.1))
                    .cornerRadius(10)
            }
        }
    }
    
    
    private var sezionePrezziProdotto: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Andamento Prezzi Prodotto")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(Color.colore4)
            
            if let prodotto = prodotto {
                graficoPrezziProdotto(prodotto: prodotto)
            } else {
                Text(nessunProdotto)
                    .foregroundColor(.white)
                    .padding(.horizontal, 30)
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                    .background(Color.colore1.opacity(0.1))
                    .cornerRadius(10)
            }
        }
        .background(Color.colore1)
        .cornerRadius(15)
    }
    
    private func graficoPrezziProdotto(prodotto: Prodotto) -> some View {
        let prezziPerSettimana = dataManager.getPrezziProdotto(prodotto: prodotto, negozio: negozioSelezionato)
        
        return Group {
            if prezziPerSettimana.isEmpty {
                Text("Nessun dato disponibile per questo prodotto")
                    .foregroundColor(.white)
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                    .background(Color.colore1.opacity(0.1))
                    .cornerRadius(10)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    Chart(prezziPerSettimana, id: \.settimana) { dato in
                        LineMark(
                            x: .value("Settimana", dato.settimana),
                            y: .value("Prezzo", dato.prezzo)
                        )
                        .foregroundStyle(Color.colore4)
                        
                        PointMark(
                            x: .value("Settimana", dato.settimana),
                            y: .value("Prezzo", dato.prezzo)
                        )
                        .foregroundStyle(Color.colore5)
                        
                        RuleMark(
                            x: .value("Settimana", dato.settimana)
                        )
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
                        .foregroundStyle(.gray.opacity(0.5))
                    }
                    .frame(width: max(UIScreen.main.bounds.width - 40, CGFloat(prezziPerSettimana.count) * 150))
                    .frame(height: 220)
                    .chartXAxis {
                        AxisMarks(values: .automatic(desiredCount: prezziPerSettimana.count)) { value in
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
                        AxisMarks(position: .leading) { valore in
                            AxisValueLabel {
                                if let prezzo = valore.as(Double.self) {
                                    Text(prezzo.formattaPrezzo() + " €")
                                        .font(.caption)
                                        .foregroundStyle(Color.colore2)
                                }
                            }
                            AxisTick()
                            AxisGridLine()
                                .foregroundStyle(Color.colore2)
                        }
                        AxisMarks(position: .trailing) { valore in
                            AxisValueLabel {
                                if let prezzo = valore.as(Double.self) {
                                    Text(prezzo.formattaPrezzo() + " €")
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
                }
                .cornerRadius(15)
            }
        }
    }
}

/****************************************************************************************************************/
/****************************************************************************************************************/
/****************************************************************************************************************/
/************************************************** Struct di supporto ****************************************/



struct StatisticaView: View {
    let titolo: String
    let valore: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(titolo)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(Color.colore1)
            HStack {
                Text(valore)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(.colore4)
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

