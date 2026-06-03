import SwiftUI

struct ListaScontriniVIEW: View {
    
    @Environment(DataManager.self) private var dataManager: DataManager
    
    // Stati per capire come filtrare gli scontrini
    @State private var testoRicerca = ""
    @State private var filtro: Filtro = .date
    @State private var ordinamento: Ordinamento = .decrescente
    @State private var filtroNegozio: Negozio?
    @State private var mostraSchermataFiltri = false
    @State private var rangeData: ClosedRange<Date>?
    @State private var rangePrezzo: ClosedRange<Double>?
    
    @State var scontrinoDaEliminare: Scontrino?
    @State var mostraAlertConferma = false
    
    // Variabili che servono in quanto si può anche modificare lo scontrino e vanno passate a ModificaScontrinoVIEW
    @State var isModificaDettagli = false
    @State var scontrinoDaModificare: Scontrino?

    

    private var scontriniFiltrati: [Scontrino] {
        dataManager.scontrini
            .filter { scontrino in
                (testoRicerca.isEmpty || scontrino.nome.localizedCaseInsensitiveContains(testoRicerca) ||
                 scontrino.numeroRicevuta.localizedCaseInsensitiveContains(testoRicerca)) &&
                (filtroNegozio == nil || scontrino.negozio == filtroNegozio) &&
                (rangeData == nil || rangeData!.contains(scontrino.data)) &&
                (rangePrezzo == nil || rangePrezzo!.contains(dataManager.calcolaTotaleScontrino(scontrino: scontrino)))
            }
            .sorted {
                filtro.ordina($0, $1, dataManager: dataManager, order: ordinamento)
            }
    }
    
    
    
    var body: some View {
        NavigationStack {
            VStack{
                
                barraRicerca
                
                if scontriniFiltrati.isEmpty {
                    scontriniFiltratiVuoti
                } else {
                    listaScontrini
                }
                
            }
            .navigationTitle("Scontrini")
            .navigationBarTitleDisplayMode(.inline)
            .background(.colore2)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack {
                        Text("Scontrini")
                            .font(.title2)
                            .fontWeight(.bold)
                        Text(sintesiFiltri)
                            .font(.headline)
                            .fontWeight(.regular)
                        
                    }
                    .foregroundStyle(.colore2)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { mostraSchermataFiltri = true }) {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .accessibilityLabel("Filtra e ordina scontrini")
                            .font(.headline)
                            .fontWeight(.regular)
                    }
                }
            }
            .sheet(isPresented: $mostraSchermataFiltri) {
                FiltriScontriniVIEW(
                    filtro: $filtro,
                    ordinamento: $ordinamento,
                    filtroNegozio: $filtroNegozio,
                    rangeData: $rangeData,
                    rangePrezzo: $rangePrezzo
                )
            }
            .sheet(isPresented: $isModificaDettagli) {
                ModificaScontrinoVIEW(
                 scontrinoNuovo: $scontrinoDaModificare,
                 prodottiNuovi: .constant([]),
                 righeScontrinoNuove:  .constant([]),
                 sinonimiNuovi:  .constant([]),
                 isTemporaneo: .constant(false)
             )
         }



            .alert("Attenzione!", isPresented: $mostraAlertConferma) {
                if let scontrino = scontrinoDaEliminare{
                    Button("Elimina", role: .destructive) {
                        dataManager.eliminaScontrino(scontrino: scontrino)
                    }
                }
                Button("Cancella", role: .cancel) {}
            } message:{ Text("Sei sicuro di voler eliminare questo scontrino?")}
        }
    }
    
    
    
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /************************************************** View di supporto ****************************************/
    
    private var barraRicerca: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.gray)
            TextField("Cerca scontrini", text: $testoRicerca)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .autocapitalization(.none)
                .disableAutocorrection(true)
        }
        .padding(25)
        .background(.colore1)
    }
    
    private var sintesiFiltri: String {
        var sintesi = [String]()
        
        sintesi.append("\(filtro.nomeFiltro) (\(ordinamento.nomeOrdinamento))")
        
        if let negozio = filtroNegozio {
            sintesi.append(negozio.rawValue)
        }
        
        if let range = rangeData {
            let formatter = DateFormatter()
            formatter.dateStyle = .short
            formatter.timeStyle = .none
            sintesi.append("\(formatter.string(from: range.lowerBound)) - \(formatter.string(from: range.upperBound))")
        }
        
        if let range = rangePrezzo {
            sintesi.append("€\(range.lowerBound.formattaPrezzo()) - €\(range.upperBound.formattaPrezzo())")
        }
        
        if sintesi.isEmpty {
            return "Nessun filtro"
        }  else if sintesi.count > 2 {
            return "\(sintesi[0]), \(sintesi[1])... +\(sintesi.count - 2)"
        } else {
            return sintesi.joined(separator: ", ")
        }
    }
    
    private var scontriniFiltratiVuoti: some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 60))
                .foregroundStyle(.colore1)
            Text("Nessuno scontrino trovato")
                .font(.title2)
                .foregroundStyle(.colore1)
            Text("Prova a modificare i filtri di ricerca")
                .font(.subheadline)
                .foregroundStyle(.colore1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.colore2)
    }
    
    private var listaScontrini: some View {
        List {
            ForEach(scontriniFiltrati, id: \.id) { scontrino in
                NavigationLink(destination: ScontrinoVIEW(scontrino: .constant(scontrino))) {
                    ScontrinoSingolo(scontrino: scontrino)
                        .swipeActions(edge: .trailing) {
                            Button {
                                scontrinoDaEliminare = scontrino
                                
                                mostraAlertConferma = true
                            } label: {
                                Label("Elimina", systemImage: "trash")
                            }
                            .padding()
                            .tint(.colore5)
                            .padding(.vertical)
                            
                        }
                        .swipeActions(edge: .leading) {
                            Button {
                                scontrinoDaModificare = scontrino
                                isModificaDettagli = true
                            } label: {
                                Label("Modifica", systemImage: "pencil")
                            }
                            .tint(.colore4)
                        }
                    
                }
                .listRowBackground(Color.colore2)
                .listRowSeparator(.hidden)
                .padding()
                .background(.white)
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.colore1, lineWidth: 1)
                )
            }
        }
        .padding(.vertical, 15)
        .listStyle(PlainListStyle())
        .background(Color.colore2)
        
    }
}




/****************************************************************************************************************/
/****************************************************************************************************************/
/****************************************************************************************************************/
/*********************************** Struct di supporto per il singolo scontrino  ***************************/

struct ScontrinoSingolo: View {
    let scontrino: Scontrino
    @Environment(DataManager.self) private var dataManager: DataManager
    
    var body: some View {
        HStack(spacing: 15) {
            scontrino.mostraImmagine()
                .resizable()
                .scaledToFill()
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .shadow(radius: 2)
            
            VStack(alignment: .leading, spacing: 5) {
                Text(scontrino.nome)
                    .font(.headline)
                    .lineLimit(1)
                    .foregroundStyle(.colore1)
                Text(scontrino.negozio.rawValue)
                    .font(.subheadline)
                    .foregroundStyle(.colore1)
                Text(scontrino.data.formatted(date: .numeric, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.colore1)
            }
            
            Spacer()
            
            Text(dataManager.calcolaTotaleScontrino(scontrino: scontrino).formattaPrezzo())
                .font(.headline)
                .foregroundStyle(.colore1)
        }
        
        
    }
}


