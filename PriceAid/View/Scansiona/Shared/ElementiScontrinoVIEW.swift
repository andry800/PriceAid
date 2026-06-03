import SwiftUI


// View che mostra i dettagli dello scontrino
struct ElementiScontrinoVIEW: View {
    
    @Environment(DataManager.self) private var dataManager: DataManager
    
    @Binding var immagineScontrino: UIImage?
    @Binding var isModificaDettagli: Bool
    @Binding var mostraAlertConferma: Bool
    
    @Binding var scontrinoNuovo: Scontrino?
    @Binding var prodottiNuovi: [Prodotto]
    @Binding var righeScontrinoNuove: [RigaScontrino]
    @Binding var sinonimiNuovi: [Sinonimo]
    @Binding var prodottiRilevati: [ScansionaManager.ProdottoRiconosciuto]
    
        
    
    var body: some View {
        if scontrinoNuovo != nil {
            VStack(spacing: 20) {
                
                bottoniHeader
                
                ScrollView {
                    VStack(spacing: 20) {
                        dettagliScontrino
                        listaProdotti
                    }
                    
                }
            }
            .background(Color.colore3.opacity(0.1))
            .sheet(isPresented: $isModificaDettagli) {
                ModificaScontrinoVIEW(scontrinoNuovo: $scontrinoNuovo,
                                      prodottiNuovi: $prodottiNuovi,
                                      righeScontrinoNuove: $righeScontrinoNuove,
                                      sinonimiNuovi: $sinonimiNuovi,
                                      isTemporaneo: .constant(true))
            }
        }
    }
    
    
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /************************************************** View di supporto ****************************************/
    
    /**
     * View che mostra i button di modifica e conferma
     */
    
    private var bottoniHeader: some View {
        HStack(spacing: 15) {
            Button(action: { isModificaDettagli = true }) {
                Text("Modifica dettagli")
                    .fontWeight(.semibold)
            }
            .buttonStyle(StileBottoniPrimari())
            
            Button(action: {
                dataManager.caricaNuoviDati(scontrino: scontrinoNuovo!,
                                            nuoviProdotti: prodottiNuovi,
                                            nuoveRigheScontrini: righeScontrinoNuove, sinonimiNuovi: sinonimiNuovi)
                mostraAlertConferma = true
            }) {
                Text("Conferma scontrino")
                    .fontWeight(.semibold)
            }
            .buttonStyle(StileBottoniPrimari())
        }

    }
    
    /**
     * View che mostra i dettagli dello scontrino
     */
    private var dettagliScontrino: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack{
                Text("Dettagli del Supermercato")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
            }
            dettaglioRiga(icon: "list.bullet.rectangle.portrait", text: "Nome: \(scontrinoNuovo!.nome)")
            dettaglioRiga(icon: "mappin.and.ellipse", text: "Indirizzo: \(scontrinoNuovo!.indirizzoNegozio)")
            dettaglioRiga(icon: "number", text: "Numero Scontrino: \(scontrinoNuovo!.numeroRicevuta)")
            dettaglioRiga(icon: "calendar", text: "Data Scontrino: \(scontrinoNuovo!.data.formatted(date: .numeric, time: .shortened))")
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.gray.opacity(0.2), radius: 10, x: 0, y: 5)
        .padding(.horizontal, 20)
    }
    /**
     * Funzione di supporto per mostrare una riga dei dettagliScontrino
     */
    private func dettaglioRiga(icon: String, text: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(.colore4)
            Text(text)
        }
    }
    
    /**
     * View che mostra la lista di articoli dello scontrino
     *
     */
    private var listaProdotti: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Articoli")
                .font(.title2)
                .fontWeight(.bold)
                .padding(.leading, 10)
            
            ForEach(prodottiNuovi, id: \.id) { p in
                VStack(spacing: 15) {
                    ForEach(DataManager.getRigheScontrino( prodotto: p, righeScontrini: righeScontrinoNuove), id: \.id) { rigaScontrino in
                        
                        singoloProdotto(for: p, of: rigaScontrino)
                        
                    }
                    
                }
                
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.gray.opacity(0.2), radius: 10, x: 0, y: 5)
        .padding([.horizontal, .bottom], 20)
    }
    /**
     * View di supporto per mostrare un singoloProdotto
     */
    private func singoloProdotto(for p: Prodotto, of rS: RigaScontrino) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text(p.nome)
                    .font(.headline)
                
                Text("Prezzo: \(rS.prezzoSingolo.formattaPrezzo())")
                    .foregroundStyle(.secondary)
                Text("Quantità: \(rS.quantita)")
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            Image(systemName: "trash")
                .foregroundStyle(.red)
                .onTapGesture {
                        DataManager.rimuoviArticolo(prodottiNuovi: $prodottiNuovi, righeScontrinoNuove: $righeScontrinoNuove, rigaScontrino: rS)
            }
        }
        .padding()
        .background(Color.colore3.opacity(0.1))
        .cornerRadius(10)
    }
    
}

/****************************************************************************************************************/
/****************************************************************************************************************/
/****************************************************************************************************************/
/***********************************  Struct di supporto per lo stile dei button   ***************************/

struct StileBottoniPrimari: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 10)
            .padding(.vertical, 10)
            .background(Color.colore4)
            .foregroundStyle(.white)
            .cornerRadius(15)
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
    }
}


