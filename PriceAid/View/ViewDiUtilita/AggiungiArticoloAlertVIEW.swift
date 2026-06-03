import SwiftUI

struct AggiungiArticoloAlertVIEW: View {
   
    @Environment(DataManager.self) private var dataManager: DataManager

    @Binding var mostraAlert: Bool
    @Binding var scontrinoId: UUID
    @Binding var prodottiNuovi: [Prodotto]
    @Binding var righeScontrinoNuove: [RigaScontrino]
    
    
    @State private var nuovoArticoloNome: String = ""
    @State private var nuovoArticoloQuantita: Int = 1
    @State private var nuovoArticoloPrezzo: Double = 0.0
    
    @State private var mostraErrore = false
    @State private var messaggioErrore = ""
    
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.3).edgesIgnoringSafeArea(.all)
            
            GeometryReader { g in
                VStack{
                    Spacer()
                    HStack{
                        Spacer()
                        VStack(spacing: 20) {
                            sezioneInformazioni
                            
                            if mostraErrore {
                                Text(messaggioErrore)
                                    .foregroundColor(.red)
                                    .font(.caption)
                            }
                            
                           sezioneButton
                        }
                        .frame(maxWidth: g.size.width*0.7)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(15)
                        .shadow(radius: 10)
                        .padding(.bottom, g.size.height*0.1)
                        Spacer()
                    }
                    Spacer()
                }
            }
        }
    }
    
    
    
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /************************************************** View di supporto ****************************************/
    
    private var sezioneInformazioni: some View{
        VStack(spacing: 20){
                Text("Nuovo Articolo")
                    .font(.headline)
                
                TextField("Nome", text: $nuovoArticoloNome)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                HStack {
                    Text("Quantità:")
                    Spacer()
                    Button(action: { if nuovoArticoloQuantita > 1 { nuovoArticoloQuantita -= 1 } }) {
                        Image(systemName: "minus.circle.fill")
                            .foregroundStyle(.colore4)
                    }
                    Text("\(nuovoArticoloQuantita)")
                        .frame(width: 30)
                    Button(action: { nuovoArticoloQuantita += 1 }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(.colore4)
                    }
                }
                
                HStack {
                    Text("Prezzo (€):")
                    TextField("Prezzo", text: Binding(
                        get: { nuovoArticoloPrezzo.formattaPrezzo() },
                        set: { if let value = Double($0.replacingOccurrences(of: ",", with: ".")) {
                            nuovoArticoloPrezzo = value
                        } }
                    ))
                    .keyboardType(.decimalPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                }
        }
    }
    
    private var sezioneButton: some View {
        HStack {
            Button("Annulla") {
                nuovoArticoloNome = ""
                nuovoArticoloPrezzo = 0.0
                nuovoArticoloQuantita = 1
                mostraAlert = false
            }
            .foregroundColor(.red)
            
            Spacer()
            
            Button("Aggiungi") {
                if validaInput() {
                    aggiungiNuovoArticolo()
                    mostraAlert = false
                }
            }
            .foregroundColor(.blue)
        }
    }
    
    
    
    
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /********************************************** Funzioni di supporto ****************************************/
    private func aggiungiNuovoArticolo() {
        
        var nuovoProdotto = Prodotto(nome: DataManager.rimuoviSpazi(nuovoArticoloNome))
        
        // Controllo sinonimi
        if let nomeSinonimo = dataManager.getSinonimoProdotto(nome: nuovoArticoloNome) {
            nuovoProdotto.setNome(nome: nomeSinonimo)
        }
        
        // Si cerca se esiste già un prodotto con lo stesso nome, se esiste si usa lo stesso prodotto
        if let idP = dataManager.prodottoEsistente(nome: nuovoProdotto.nome, escludi: nuovoProdotto.id) {
            nuovoProdotto = DataManager.getElementByUUID(arr: dataManager.prodotti, id: idP) as! Prodotto
        } else if let prodottoEsistente = prodottiNuovi.first(where: { DataManager.comparaStringa(stringa1: $0.nome, stringa2: nuovoProdotto.nome) }) {
            nuovoProdotto = prodottoEsistente
        }
        
        
        // Si aggiunge ai prodotti
        if !prodottiNuovi.contains(where: {$0.id == nuovoProdotto.id}){
            prodottiNuovi.append(nuovoProdotto)
        }
        
        // Si crea e si aggiunge la nuova riga
        let nuovaRiga = RigaScontrino(prodotto: nuovoProdotto.id,
                                      scontrino: scontrinoId,
                                      quantita: nuovoArticoloQuantita,
                                      prezzoSingolo: nuovoArticoloPrezzo)
        righeScontrinoNuove.append(nuovaRiga)
        
        
        // Si resettano i valori
        nuovoArticoloNome = ""
        nuovoArticoloQuantita = 1
        nuovoArticoloPrezzo = 0.0
        
    }
    
    private func validaInput() -> Bool {
        if nuovoArticoloNome.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            mostraErrore = true
            messaggioErrore = "Il nome dell'articolo non può essere vuoto."
            return false
        }
        
        if nuovoArticoloPrezzo <= 0 {
            mostraErrore = true
            messaggioErrore = "Il prezzo deve essere maggiore di zero."
            return false
        }
        
        mostraErrore = false
        return true
    }
}


