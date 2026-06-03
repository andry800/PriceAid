import SwiftUI

struct ListaProdottiVIEW: View {
    
    @Environment(DataManager.self) private var dataManager: DataManager
    
    // Stati per capire come filtrare i prodotto
    @State private var testoRicerca: String = ""
    @State private var filtro: OpzioniFiltri = .all
    @State private var ordinamento: OpzioniOrdinamento = .name
    @State private var isCrescente = true
    
    @State private var mostraAlertConferma = false
    @State private var prodottoDaEliminare: Prodotto?
    
    @State private var prodottoDaModificare: Prodotto?
    
    private  var prodottiFiltrati: [Prodotto] {
        var prodotti = dataManager.prodotti
        
        if !testoRicerca.isEmpty {
            prodotti = prodotti.filter { $0.nome.lowercased().contains(testoRicerca.lowercased()) }
        }
        
        switch filtro {
        case .recent:
            
            // Si prendono i prodotti dagli ultimi 2 scontrini
            let scontriniRecenti = Array(dataManager.scontrini.sorted { $0.data > $1.data }.prefix(2))
            let IdProdottiRecenti = Set(scontriniRecenti.flatMap { scontrino in
                dataManager.prodottiInScontrino(scontrino: scontrino).map { $0.id }
            })
            prodotti = prodotti.filter { IdProdottiRecenti.contains($0.id) }
        default:
            break
        }
        
        // Per ridurre il numero di volte in cui viene ordinato
        let scontriniOrdinati = dataManager.scontrini.sorted(by: { $0.data > $1.data })
        prodotti.sort { (p1, p2) in
            let risultato: Bool
            switch ordinamento {
            case .name:
                risultato = p1.nome < p2.nome
            case .price:
                let price1 = dataManager.ultimoPrezzoProdottoOrdinati(prodotto: p1, scontriniOrdinati: scontriniOrdinati) ?? 0
                let price2 = dataManager.ultimoPrezzoProdottoOrdinati(prodotto: p2, scontriniOrdinati: scontriniOrdinati) ?? 0
                risultato = price1 < price2
            }
            return isCrescente ? risultato : !risultato
        }
        
        return prodotti
    }
    
    
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0){
                Group{
                    barraRicerca
                    barraFiltri
                }
                .padding()
                .background(.colore1)
                
                if !prodottiFiltrati.isEmpty {
                    listaProdotti
                } else {
                    prodottiFiltratiVuoti
                }
            }
            .navigationTitle("Prodotti")
            .navigationBarTitleDisplayMode(.inline)
            .background(Color.colore2)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Prodotti")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.colore2)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    menuOrdinamento
                }
            }
            .sheet(item: $prodottoDaModificare) { prodotto in
                ModificaProdottoVIEW(prodotto: .constant(prodotto))
            }
            .alert("Attenzione!", isPresented: $mostraAlertConferma) {
                if let prodotto = prodottoDaEliminare{
                    Button("Elimina", role: .destructive) {
                        dataManager.rimuoviProdotto(prodotto)
                    }
                }
                Button("Cancella", role: .cancel) {}
            } message:{ Text("Sei sicuro di voler eliminare questo prodotto?")}

            
            
            
        }
    }
    
    
    /************************************************************************************/
    /************************************************************************************/
    /************************************************************************************/
    /*********************************** View di supporto  ***************************/
    
    var barraRicerca: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.gray)
            TextField("Cerca prodotto", text: $testoRicerca)
                .textFieldStyle(RoundedBorderTextFieldStyle())
        }
        .background(.colore1)
    }
    
    var barraFiltri: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 15) {
                ForEach(OpzioniFiltri.allCases, id: \.self) { option in
                    BottoneFiltro(titolo: option.rawValue, isSelezionato: filtro == option) {
                        filtro = option
                    }
                }
            }
        }
    }
    
    var listaProdotti: some View {
        List {
            ForEach(prodottiFiltrati, id: \.id) { prodotto in
                NavigationLink(destination: ProdottoVIEW(prodotto: .constant(prodotto))) {
                    SingoloProdotto(prodotto: prodotto)
                    
                    
                }
                .swipeActions(edge: .trailing) {
                    Button {
                        prodottoDaEliminare = prodotto
                        mostraAlertConferma = true
                    } label: {
                        Label("Elimina", systemImage: "trash")
                    }
                    .tint(.colore5)
                }
                .swipeActions(edge: .leading) {
                    Button {
                        prodottoDaModificare = prodotto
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
        .padding(.vertical, 15)
        .listStyle(PlainListStyle())
        .background(.colore2)
        
        
        
    }
    
    private var prodottiFiltratiVuoti: some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 60))
                .foregroundStyle(.colore1)
            Text("Nessun prodotto trovato")
                .font(.title2)
                .foregroundStyle(.colore1)
            Text("Prova a modificare i filtri di ricerca")
                .font(.subheadline)
                .foregroundStyle(.colore1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.colore2)
    }
    
    var menuOrdinamento: some View {
        Menu {
            ForEach(OpzioniOrdinamento.allCases, id: \.self) { option in
                Button(action: {
                    if ordinamento == option {
                        isCrescente.toggle()
                    } else {
                        ordinamento = option
                        isCrescente = true
                    }
                }) {
                    HStack {
                        Text(option.rawValue)
                        if ordinamento == option {
                            Image(systemName: isCrescente ? "arrow.up" : "arrow.down")
                        }
                    }
                }
            }
        } label: {
            Image(systemName: "arrow.up.arrow.down")
        }
    }
    
    
    struct BottoneFiltro: View {
        let titolo: String
        let isSelezionato: Bool
        let action: () -> Void
        
        var body: some View {
            Button(action: action) {
                Text(titolo)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(isSelezionato ? Color.colore4 : Color.white.opacity(0.5))
                    .foregroundStyle(isSelezionato ? .white : .primary)
                    .cornerRadius(20)
            }
        }
    }
    
    
    /**************************************************************************************************************/
    /**************************************************************************************************************/
    /**************************************************************************************************************/
    /*********************************** Struct di supporto per il singolo prodotto  ***************************/
    
    
    struct SingoloProdotto: View {
        let prodotto: Prodotto
        @Environment(DataManager.self) private var dataManager: DataManager
        
        var body: some View {
            HStack(spacing: 15) {
                prodotto.mostraImmagine()
                    .resizable()
                    .scaledToFit()
                    .frame(width: 60, height: 60)
                    .cornerRadius(10)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(prodotto.nome)
                        .font(.headline)
                        .foregroundStyle(.colore1)
                    if let ultimoPrezzo = dataManager.ultimoPrezzoProdotto(prodotto: prodotto) {
                        Text("Ultimo prezzo: \(ultimoPrezzo.formattaPrezzo())")
                            .font(.subheadline)
                            .foregroundStyle(.colore1)
                    }
                    if let migliorPrezzo = dataManager.migliorPrezzoProdotto(prodotto: prodotto).0{
                        HStack {
                            Text("Miglior prezzo: \(migliorPrezzo.formattaPrezzo())")
                                .font(.subheadline)
                                .foregroundStyle(.colore4)
                            if let negozio = dataManager.migliorPrezzoProdotto(prodotto: prodotto).1{
                                Image(negozio.logo)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 20, height: 20)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(Color.colore4, lineWidth: 2))
                            }
                            
                        }
                    }
                }
            }
            
        }
        
    }
    
    
}

/****************************************************************************************************************/
/****************************************************************************************************************/
/****************************************************************************************************************/
/************************************************** Enum di supporto ****************************************/


enum OpzioniFiltri: String, CaseIterable {
    case all = "Tutti"
    case recent = "Recenti"
}

enum OpzioniOrdinamento: String, CaseIterable {
    case name = "Nome"
    case price = "Prezzo"
}



