import SwiftUI

// View per modificare i dettagli dello scontrino
struct ModificaScontrinoVIEW: View {
    
    @Environment(DataManager.self) private var dataManager: DataManager
    
    @Binding var scontrinoNuovo: Scontrino?
    @Binding var prodottiNuovi: [Prodotto]
    @Binding var righeScontrinoNuove: [RigaScontrino]
    @Binding var sinonimiNuovi: [Sinonimo]
    
    @Environment(\.presentationMode) var presentationMode

    // Binding per far capire se i dati sono temporanei o no
    // Quando non sono temporanei al salvataggio vengono modificate direttamente le strutture dati
    @Binding var isTemporaneo: Bool

    // Stati per gestire gli alert
    @State private var mostraAlert = false
    @State private var messaggioAlert = ""
    @State private var mostraAlertNuovoArticolo = false
    
    // Stati necessari per conservare i salvataggi
    @State private var nomeNuovoTemp: String = ""
    @State private var indirizzoNuovoTemp: String = ""
    @State private var numeroScontrinoNuovoTemp: String = ""
    @State private var dataNuovaTemp: Date = Date()
    
    @State private var prodottiNuoviTemp: [Prodotto] = []
    @State private var righeScontrinoNuoveTemp: [RigaScontrino] = []
    @State private var sinonimiNuoviTemp: [Sinonimo] = []

    
    var body: some View {
        if let s = scontrinoNuovo {
            NavigationView {

                    
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 20) {
                            sezioneDettagliScontrino
                            sezioneArticoli
                        }
                        .padding()
                    }
                    
                    
                }
                .toolbarBackground(.colore3.opacity(0.2), for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
                .navigationTitle("Modifica Dettagli")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .principal) {
                        VStack {
                            Text("Modifica dettagli")
                                .font(.title3)
                                .fontWeight(.semibold)
                        }
                    }
                }
                .navigationBarItems(trailing: salvaButton)
                .onAppear{
                    
                    nomeNuovoTemp = s.nome
                    indirizzoNuovoTemp = s.indirizzoNegozio
                    numeroScontrinoNuovoTemp = s.numeroRicevuta
                    dataNuovaTemp = s.data
                    if isTemporaneo {
                        prodottiNuoviTemp = prodottiNuovi
                        righeScontrinoNuoveTemp = righeScontrinoNuove
                        sinonimiNuoviTemp = sinonimiNuovi
                    } else {
                        prodottiNuoviTemp = dataManager.prodottiInScontrino(scontrino: s)
                        righeScontrinoNuoveTemp = dataManager.righeScontrini.filter { $0.scontrino == s.id }
                        sinonimiNuoviTemp = dataManager.sinonimi
                    }
                    
                }
                .background(.colore3.opacity(0.2))
                .overlay(
                    Group {
                        if mostraAlertNuovoArticolo {
                            
                            AggiungiArticoloAlertVIEW(mostraAlert: $mostraAlertNuovoArticolo, scontrinoId: .constant(s.id), prodottiNuovi: $prodottiNuoviTemp, righeScontrinoNuove: $righeScontrinoNuoveTemp)

                        }
                    }
                )
                .alert("Attenzione!", isPresented: $mostraAlert) {
                    Button("OK", role: .cancel) {}
                } message:{ Text(messaggioAlert) }
                   
            }
        }
    }
    
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /************************************************** View di supporto ****************************************/
    
    
    /******************************/
    /******************************/
    /** DETTAGLI SCONTRINO **/
    private var sezioneDettagliScontrino: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Dettagli del Supermercato")
                .font(.headline)
                .padding(.bottom, 5)
            
            TextFieldPersonalizzato(icona: "list.bullet.rectangle.portrait", placeholder: "Nome", testo: Binding(
                get: { nomeNuovoTemp },
                set: {
                    
                    if (dataManager.scontrinoEsistente(nome: $0 , escludi: scontrinoNuovo!.id) != nil){
                        messaggioAlert = "Esiste già uno scontrino con questo nome."
                        mostraAlert = true
                    } else {
                        nomeNuovoTemp = $0
                    }
                    
                }
            ))
            
            TextFieldPersonalizzato(icona: "mappin.and.ellipse", placeholder: "Indirizzo", testo: Binding(
                get: { indirizzoNuovoTemp },
                set: { indirizzoNuovoTemp = $0 }
            ))
            
            TextFieldPersonalizzato(icona: "number", placeholder: "Numero scontrino", testo: Binding(
                get: { numeroScontrinoNuovoTemp },
                set: { numeroScontrinoNuovoTemp = $0 }
            ))
            
            DatePickerPersonalizzato
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.gray.opacity(0.2), radius: 10, x: 0, y: 5)
    }
    
    private func TextFieldPersonalizzato(icona: String, placeholder: String, testo: Binding<String>) -> some View {
        HStack {
            Image(systemName: icona)
                .foregroundStyle(.gray)
            TextField(placeholder, text: testo)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
    
    private var DatePickerPersonalizzato: some View {
        HStack {
            Image(systemName: "calendar")
                .foregroundStyle(.gray)
            DatePicker("Data:", selection: Binding(
                get: { dataNuovaTemp },
                set: { dataNuovaTemp = $0 }
            ), in: ...Date.now, displayedComponents: [.date, .hourAndMinute])
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
    
    /******************************/
    /******************************/
    /** DETTAGLI ARTICOLI **/
    private var sezioneArticoli: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Articoli")
                .font(.headline)
                .padding(.bottom, 5)
                .padding(.leading, 10)
            
            ForEach($prodottiNuoviTemp , id: \.id) { $p in
                VStack(spacing: 15) {
                    ForEach(DataManager.getRigheScontrino( prodotto: p, righeScontrini: righeScontrinoNuoveTemp), id: \.id) { rigaScontrino in
                        singoloArticolo(prodotto: $p, rigaScontrino: rigaScontrino, rSIndex:
                                        DataManager.getIndexByUUID(arr: righeScontrinoNuoveTemp, id: rigaScontrino.id)! )
                            
                    }
                    
                }
                
            }
            aggiungiArticoloButton
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.gray.opacity(0.2), radius: 10, x: 0, y: 5)
    }
    
    private func singoloArticolo(prodotto: Binding<Prodotto>, rigaScontrino: RigaScontrino, rSIndex: Int) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                TextField("Nome articolo", text: Binding(
                    get: { prodotto.wrappedValue.nome },
                    set: {
                        let value = $0
                        if value != prodotto.wrappedValue.nome {
                            if (dataManager.prodottoEsistente(nome: value, escludi: prodotto.wrappedValue.id) != nil) {
                                messaggioAlert = "Esiste già un prodotto con questo nome. In questa fase non è possibile unificarli."
                                mostraAlert = true
                            } else if prodottiNuoviTemp.contains(where:{$0.nome == value}){
                                messaggioAlert = "Esiste già un prodotto con questo nome in questo scontrino. In questa fase non è possibile unificarli."
                                mostraAlert = true
                            } else if dataManager.sinonimoEsistente(nome: value) != nil {
                                messaggioAlert = "Esiste un sinonimo per questo nome (\"\(value)\"). Lasciandolo nessun prodotto dei nuovi scontrini verrò aggiunto a questo prodotto.\n Per inserire questo nome devi rimuovere il sinonimo o modificare il nome dalla schermata del prodotto."
                                mostraAlert = true
                            } else {
                                DataManager.cambiaNome(prodotto: prodotto, nuovoNome: value, sinonimiNuovi: $sinonimiNuoviTemp)
                                
                            }

                        }
                        
                        
                    }
                ) )
                .font(.headline)
                
                Spacer()
                
                Button(action: {
                    DataManager.rimuoviArticolo( prodottiNuovi: $prodottiNuoviTemp, righeScontrinoNuove: $righeScontrinoNuoveTemp, rigaScontrino: rigaScontrino)
                }) {
                    Image(systemName: "trash")
                        .foregroundStyle(.red)
                }
            }
            
            
            HStack(spacing: 20) {
                VStack(alignment: .leading) {
                    Text("Prezzo (€)")
                        .font(.caption)
                        .foregroundStyle(.gray)
                    TextField("Prezzo", text: Binding(
                        get: { righeScontrinoNuoveTemp[rSIndex].prezzoSingolo.formattaPrezzo() },
                        set: { if let value = Double($0.replacingOccurrences(of: ",", with: ".")) {
                            righeScontrinoNuoveTemp[rSIndex].setPrezzoSingolo(prezzoSingolo: value)
                            
                        } }
                    ))
                    .keyboardType(.decimalPad)
                    .frame(width: 80)
                    .padding(5)
                    .background(Color.white)
                    .cornerRadius(5)
                }
                
                VStack(alignment: .leading) {
                    Text("Quantità")
                        .font(.caption)
                        .foregroundStyle(.gray)
                    HStack {
                        Button(action: {
                            if righeScontrinoNuoveTemp[rSIndex].quantita > 1 {
                                righeScontrinoNuoveTemp[rSIndex].setQuantita(quantita:righeScontrinoNuoveTemp[rSIndex].quantita - 1)
                                
                            }
                        }) {
                            Image(systemName: "minus.circle.fill")
                                .foregroundStyle(.colore4)
                        }
                        
                        Text("\(righeScontrinoNuoveTemp[rSIndex].quantita)")
                            .frame(width: 30)
                            .multilineTextAlignment(.center)
                            .padding(5)
                            .background(Color.white)
                            .cornerRadius(5)
                        
                        Button(action: {
                            righeScontrinoNuoveTemp[rSIndex].setQuantita(quantita:righeScontrinoNuoveTemp[rSIndex].quantita + 1)

                        }) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(.colore4)
                        }
                    }
                }
            }
            
        }
        .padding()
        .background(Color.colore3.opacity(0.1))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.colore4, lineWidth: 1)
        )
    }
    
    
    
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /************************************************** Button schermata ****************************************/
    
    /**
     * Button per aggiungere prodotti
     *
     */
    private var aggiungiArticoloButton: some View {
        Button(action: {
            mostraAlertNuovoArticolo = true
        }) {
            HStack {
                Image(systemName: "plus.circle.fill")
                Text("Aggiungi articolo")
                    .fontWeight(.semibold)
            }
            .frame(minWidth: 0, maxWidth: .infinity)
            .padding()
            .background(Color.colore4)
            .foregroundStyle(.white)
            .cornerRadius(10)
        }
        .buttonStyle(PlainButtonStyle())
        .padding(.top)
    }
   
    
    /**
     Funzione che valida l'input prima di salvare i dati
     */
    private func validaInput() -> Bool {
        
        // Verifica dei dati validi dello scontrino
        
        if nomeNuovoTemp.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            messaggioAlert = "Il nome dello scontrino non può essere vuoto."
            mostraAlert = true
            return false
        }
        
        if indirizzoNuovoTemp.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            messaggioAlert = "L'indirizzo del negozio non può essere vuoto."
            mostraAlert = true
            return false
        }
        
        if numeroScontrinoNuovoTemp.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            messaggioAlert = "Il numero dello scontrino non può essere vuoto."
            mostraAlert = true
            return false
        }
        
        // Verifica dei dati validi dei prodotti
        
        if prodottiNuoviTemp.isEmpty {
            messaggioAlert = "Lo scontrino deve contenere almeno un articolo."
            mostraAlert = true
            return false
        }
        
        for (index, prodotto) in prodottiNuoviTemp.enumerated() {
            if prodotto.nome.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                messaggioAlert = "Il nome dell'articolo #\(index + 1) non può essere vuoto."
                mostraAlert = true
                return false
            }
            
            let righeArticolo = DataManager.getRigheScontrino(prodotto: prodotto, righeScontrini: righeScontrinoNuoveTemp)
            for riga in righeArticolo {
                if riga.quantita <= 0 {
                    messaggioAlert = "La quantità dell'articolo '\(prodotto.nome)' deve essere maggiore di zero."
                    mostraAlert = true
                    return false
                }
                if riga.prezzoSingolo <= 0 {
                    messaggioAlert = "Il prezzo dell'articolo '\(prodotto.nome)' deve essere maggiore di zero."
                    mostraAlert = true
                    return false
                }
            }
        }
        
        return true
        
    }
    
    /**
     * Button per salvare le modifiche
     */
    private var salvaButton: some View {
        Button(action: {
            if validaInput() {
                if isTemporaneo {
                    
                    if let s = scontrinoNuovo {
                        let nome : String? = (DataManager.rimuoviSpazi(s.nome) == DataManager.rimuoviSpazi(nomeNuovoTemp)) ? nil : DataManager.rimuoviSpazi(nomeNuovoTemp)
                        let numeroRicevuta : String? = (DataManager.rimuoviSpazi(s.numeroRicevuta) == DataManager.rimuoviSpazi(numeroScontrinoNuovoTemp)) ? nil : DataManager.rimuoviSpazi(numeroScontrinoNuovoTemp)
                        let indirizzoNegozio : String? = (DataManager.rimuoviSpazi(s.indirizzoNegozio) == DataManager.rimuoviSpazi(indirizzoNuovoTemp)) ? nil : DataManager.rimuoviSpazi(indirizzoNuovoTemp)
                        let data : Date? = (s.data == dataNuovaTemp) ? nil : dataNuovaTemp
                        
                        scontrinoNuovo?.aggiorna(nome: nome, numeroRicevuta: numeroRicevuta, immagine: nil, negozio: nil, indirizzoNegozio: indirizzoNegozio, data: data)
                    }
                    prodottiNuovi = prodottiNuoviTemp
                    righeScontrinoNuove = righeScontrinoNuoveTemp
                    sinonimiNuovi = sinonimiNuoviTemp
                } else {
                    if let s = scontrinoNuovo{
                        
                        dataManager.modificaScontrino(s, nuovoNome: nomeNuovoTemp, nuovaNumeroRicevuta: numeroScontrinoNuovoTemp, nuovoIndirizzoNegozio: indirizzoNuovoTemp, nuovaData: dataNuovaTemp)
                        
                        dataManager.aggiornaScontrino(scontrinoNuovo: s, prodottiNuovi: prodottiNuoviTemp, righeScontrinoNuove: righeScontrinoNuoveTemp, sinonimiNuovi: sinonimiNuoviTemp)
                    }
                    
                }
                presentationMode.wrappedValue.dismiss()
            }
        }) {
            Text("Salva")
                .fontWeight(.bold)
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(Color.colore4)
                .foregroundStyle(.white)
                .cornerRadius(8)
        }
    }
    
    
}



