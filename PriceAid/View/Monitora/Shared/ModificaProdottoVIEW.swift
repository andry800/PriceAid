import SwiftUI
import Observation


struct ModificaProdottoVIEW: View {
    
    @Environment(DataManager.self) private var dataManager: DataManager
    @Binding var prodotto: Prodotto
    

    @State private var nome: String
    @State private var descrizione: String
    @State private var immagine: UIImage?
    @State private var mostraAlertVuoto = false
    
    
    // Alert conferma nomi
    @State private var mostraAlertNome = false
    @State private var mostraAlertConferma = false
    
    @State private var mostraAlertSinonimo = false

    @State private var messaggioAlert = ""
    
    // Inserimento immagine
    @State private var mostraAlertImmagine = false
    @State private var isMediaSheetShown = false // Mostrare sheet inserimento immagine
    @State private var tipoRisorsa: UIImagePickerController.SourceType = .photoLibrary // Tipo di inserimento immagine

    
    
    @Environment(\.presentationMode) var presentationMode
    
    init(prodotto: Binding<Prodotto>) {
        self._prodotto = prodotto
        _nome = State(initialValue: prodotto.wrappedValue.nome)
        _descrizione = State(initialValue: prodotto.wrappedValue.descrizione)
        _immagine = State(initialValue: prodotto.wrappedValue.getUIImage())
    }
    
    var body: some View {
        NavigationView {
            Form {
                
                immagineProdotto
                    .listRowBackground(Color.colore2)
                    .listRowInsets(.init())
                
                
                Group{
                    
                    nomeProdotto
                    descrizioneProdotto
                }
                .listRowBackground(Color.colore1)
                .listRowSeparator(.hidden)
                
            }
            .background(Color.colore2)
            .scrollContentBackground(.hidden)
            .foregroundColor(.colore2)
            .tint(.colore2)
            .navigationBarItems(
                leading: Text("Modifica Prodotto")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.colore4)
                    .padding(.leading, 30),
                trailing: Button("Applica") {
                    salvaProdotto()
                }
                    .foregroundStyle(.colore1)
            )
            .sheet(isPresented: $isMediaSheetShown) {
                SelezionaImmagineVIEW(immagine: $immagine, isMediaSheetShown: $isMediaSheetShown, tipoRisorsa: $tipoRisorsa, isProcessing: .constant(false))
                
            }
            // Alert immagine
            .alert("Aggiornare l'immagine", isPresented: $mostraAlertImmagine) {
                
                Button("Galleria") {
                    tipoRisorsa = .photoLibrary
                    isMediaSheetShown = true
                }
                Button("Camera"){
                    tipoRisorsa = .camera
                    isMediaSheetShown = true
                }
                Button("Annulla", role: .cancel) { }
            } message:{ Text(messaggioAlert)}
            
            
            // Alert nome vuoto
                .alert("Attenzione!", isPresented: $mostraAlertVuoto) {
                    Button("Ok", role: .cancel) {}
                }message:{ Text(messaggioAlert)}
            
            // Alert nome uguale
                .alert("Attenzione!", isPresented: $mostraAlertNome) {
                    Button("Procedi") { mostraAlertConferma = true}
                    Button("Cancella", role: .cancel) {}
                } message:{ Text(messaggioAlert)}
                .alert("Conferma", isPresented: $mostraAlertConferma) {
                    
                    if let altro = dataManager.prodottoEsistente(nome: DataManager.correggiString(nome), escludi: prodotto.id) {
                        
                        Button(prodotto.nome, role: .destructive) {
                            dataManager.unisciProdotti(prodotto1: prodotto.id, prodotto2: altro)
                            dataManager.modificaProdotto(prodotto, nuovoNome: DataManager.rimuoviSpazi(nome), nuovaDescrizione: descrizione,nuovaImmagine: immagine)
                            presentationMode.wrappedValue.dismiss()
                            
                        }
                        Button( (DataManager.getElementByUUID(
                            arr: dataManager.prodotti,
                            id: altro ) as! Prodotto).nome, role: .destructive
                        ){
                            dataManager.unisciProdotti(prodotto1: altro, prodotto2: prodotto.id)
                            dataManager.modificaProdotto(prodotto, nuovoNome: DataManager.rimuoviSpazi(nome), nuovaDescrizione: descrizione,nuovaImmagine: immagine)
                            presentationMode.wrappedValue.dismiss()
                            
                            
                        }
                        
                    }
                    
                    Button("Annulla", role: .cancel) { }
                } message:{ Text("Confermando i due prodotti verranno uniti. (!!Seleziona il prodotto da cui verranno prese foto e descrizione).")}
            
            // Alert sinonimo
                .alert("Attenzione!", isPresented: $mostraAlertSinonimo) {
                    
                    Button("Procedi comunque", role: .destructive) {
                        
                        dataManager.modificaProdotto(prodotto, nuovoNome: DataManager.rimuoviSpazi(nome), nuovaDescrizione: descrizione,nuovaImmagine: immagine)
                        presentationMode.wrappedValue.dismiss()
                        
                    }
                    Button( "Procedi eliminando sinonimo", role: .destructive){
                        dataManager.sinonimi.removeAll{ $0.id == dataManager.sinonimoEsistente(nome: DataManager.correggiString(nome)) }
                        dataManager.modificaProdotto(prodotto, nuovoNome: DataManager.rimuoviSpazi(nome), nuovaDescrizione: descrizione,nuovaImmagine: immagine)
                        presentationMode.wrappedValue.dismiss()
                        
                        
                    }
                    Button("Annulla", role: .cancel) { }
                } message:{ Text(messaggioAlert)}
            
            
            
            
            
        }
    }
    
    
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /************************************************** View di supporto ****************************************/

    private var immagineProdotto: some View {
        
            Section(
                header: HStack(spacing: 10){
                    Text("Modifica immagine Prodotto")
                        .foregroundStyle(.colore1)
                        .fontWeight(.bold)
                    if immagine != UIImage(named: "immagine_mancante"){
                        Spacer()
                        Button(action: {immagine = UIImage(named: "immagine_mancante")}) {
                            Image(systemName: "trash.circle.fill")
                                .foregroundColor(.colore5)
                                .font(.title3)
                                .fontWeight(.bold)
                        }
                        Spacer()
                    }
                }
            ) {
                if let immagine = immagine {
                    HStack{
                        Spacer()
                        Image(uiImage: immagine)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 250)
                            .clipShape(RoundedRectangle(cornerRadius: 15))
                            .onTapGesture {
                                messaggioAlert = "Seleziona la modalità con cui vuoi aggiornare l'immagine del prodotto"
                                mostraAlertImmagine = true
                            }
                            .padding(.top,10)
                        Spacer()
                    }
                    
                    
                }
            }
    }
    private var nomeProdotto: some View {
        Section(
            header: Text("Modifica nome Prodotto")
                .foregroundStyle(.colore1)
                .fontWeight(.bold)
        ) {
            TextField("Nome", text: $nome)
            
        }
    }
    private var descrizioneProdotto: some View {
        
        Section(
            header: Text("Modifica descrizione Prodotto")
                .foregroundStyle(.colore1)
                .fontWeight(.bold)
        ) {
            TextEditor(text: $descrizione)
                .frame(height: 150)
        }
    }
    
    
    
    /**
     Funzione che valida l'input prima di salvare i dati
     */
    private func validaInput() -> Bool {
        
        // Si verifica che il nome non sia vuoto
        guard !nome.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            mostraAlertVuoto = true
            messaggioAlert = "Il nome del prodotto non può essere vuoto."
            return false
        }
        
        // Si verifica che il nome non sia già in uso
        if dataManager.prodottoEsistente(nome: DataManager.correggiString(nome), escludi: prodotto.id) != nil {
            mostraAlertNome = true
            messaggioAlert = "Esiste già un prodotto con questo nome."
            return false
        }
        
        // Si verifica che non sia presente un sinonimo per il nome
        if dataManager.sinonimoEsistente(nome: DataManager.correggiString(nome)) != nil {
            mostraAlertSinonimo = true
            messaggioAlert = "Esiste un sinonimo per questo nome. Lasciandolo nessun prodotto dei nuovi scontrini verrò aggiunto a questo prodotto."
            return false
        }
        
        return true
        
    }
    
    private func salvaProdotto() {
        if validaInput() {
            // Si salvano le modifiche
            dataManager.modificaProdotto(prodotto, nuovoNome: DataManager.rimuoviSpazi(nome), nuovaDescrizione: descrizione, nuovaImmagine: immagine)
            presentationMode.wrappedValue.dismiss()
        }
    }
    
  
}


