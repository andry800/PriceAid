import SwiftUI


/**
 * View che permette di gestire il caricamento di uno scontrino
 *
 */
struct ScansionaVIEW: View {
    
    @Environment(DataManager.self) private var dataManager: DataManager
    
    // Stati per gestire le funzionalita della schermata
    @State private var immagineScontrino: UIImage? // Immagine dello scontrino
    @State private var tipoRisorsa: UIImagePickerController.SourceType = .photoLibrary // Tipo di inserimento immagine
    @State private var isMediaSheetShown = false // Mostrare sheet inserimento immagine
    @State private var ritagliaImmagine = true // Abilitare il ritagliamento automatico dell'immagine
    @State private var mostraAlertInfo = false // Mostrare consigli scansione
    @State private var isProcessing = false // Mostrare caricamento
    @State private var isImmagineFullScreen = false // Mostrare immagine full screen
    @State private var mostraAlertScontrino = false // Mostrare rilevata presenza scontrino
    @State private var errore: MessaggioErrore? // Mostare messaggio errore
    @State private var isModificaDettagli = false // Permettere di modificare i dati
    @State private var mostraAlertConferma = false // Mostrare conferma salvataggio
    
    // Stati per gestire i nuovi dati inseriti dall'utente
    @State private var negozioSelezionato: Negozio?
    @State private var scontrinoNuovo: Scontrino?
    @State private var prodottiNuovi: [Prodotto] = []
    @State private var righeScontrinoNuove: [RigaScontrino] = []
    @State private var sinonimiNuovi: [Sinonimo] = []
    @State private var prodottiRilevati: [ScansionaManager.ProdottoRiconosciuto] = []
    
    
    
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing:0) {
                    if negozioSelezionato == nil {
                        SelezionaNegozioVIEW(negozioSelezionato: $negozioSelezionato)
                            .transition(.opacity)
                    } else {
                        negozioHeader
                            .transition(.slide)
                        
                        ImmagineScansioneVIEW(
                            immagineScontrino: $immagineScontrino,
                            tipoRisorsa: $tipoRisorsa,
                            isMediaSheetShown: $isMediaSheetShown,
                            isProcessing: $isProcessing,
                            isImmagineFullScreen: $isImmagineFullScreen,
                            errore: $errore,
                            scontrinoNuovo: $scontrinoNuovo,
                            prodottiNuovi: $prodottiNuovi,
                            righeScontrinoNuove: $righeScontrinoNuove,
                            sinonimiNuovi: $sinonimiNuovi,
                            prodottiRilevati: $prodottiRilevati
                        )
                        .transition(.opacity)
                        
                        if immagineScontrino == nil && !isProcessing{
                            sezioneConsigli
                        }
                        
                        Group{
                            if isProcessing {
                                caricamentoView
                                    .transition(.scale)
                            } else if scontrinoNuovo != nil {
                                ElementiScontrinoVIEW(
                                    immagineScontrino: $immagineScontrino,
                                    isModificaDettagli: $isModificaDettagli,
                                    mostraAlertConferma: $mostraAlertConferma,
                                    scontrinoNuovo: $scontrinoNuovo,
                                    prodottiNuovi: $prodottiNuovi,
                                    righeScontrinoNuove: $righeScontrinoNuove,
                                    sinonimiNuovi: $sinonimiNuovi,
                                    prodottiRilevati: $prodottiRilevati
                                )
                                .transition(.move(edge: .bottom))
                            }
                        }
                        .padding(.top, 10)
                    }
                }
                
            }
            .background(.colore2)
            .toolbarBackground(.colore1, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .navigationTitle("Scansione Scontrino")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack {
                        Text("Scansione Scontrino")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundStyle(.colore2)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        withAnimation {
                            negozioSelezionato = nil
                            scontrinoNuovo?.eliminaImmagineScontrino()
                            DataManager.cancellaDati(immagineScontrino: $immagineScontrino, scontrinoNuovo: $scontrinoNuovo, prodottiNuovi: $prodottiNuovi, righeScontrinoNuove: $righeScontrinoNuove, prodottiRilevati: $prodottiRilevati, sinonimiNuovi: $sinonimiNuovi)
                        }
                    }) {
                        Image(systemName: "arrow.counterclockwise")
                            .foregroundStyle(.colore4)
                    }
                    .opacity(negozioSelezionato != nil ? 1 : 0)
                    .disabled(isProcessing)
                }
            }
            .sheet(isPresented: $isMediaSheetShown) {
                SelezionaImmagineVIEW(immagine: $immagineScontrino, isMediaSheetShown: $isMediaSheetShown, tipoRisorsa: $tipoRisorsa, isProcessing: $isProcessing)
                    .onDisappear {
                        if immagineScontrino != nil {
                            elaboraImmagine()
                        } else {
                            isProcessing = false
                        }
                    }
            }
            .fullScreenCover(isPresented: $isImmagineFullScreen) {
                if let immagineScontrino = immagineScontrino {
                    ImmagineFullScreenVIEW(immagine: immagineScontrino, isImmagineFullScreen: $isImmagineFullScreen)
                }
            }
            .alert(item: $errore) { errore in
                Alert(title: Text("Errore"), message: Text(errore.message), dismissButton: .default(Text("OK")))
            }
            .alert("Scontrino confermato!", isPresented: $mostraAlertConferma) {
                Button("OK", role: .cancel) {
                    DataManager.cancellaDati(immagineScontrino: $immagineScontrino,
                                             scontrinoNuovo: $scontrinoNuovo,
                                             prodottiNuovi: $prodottiNuovi,
                                             righeScontrinoNuove: $righeScontrinoNuove,
                                             prodottiRilevati: $prodottiRilevati,
                                             sinonimiNuovi: $sinonimiNuovi)
                    negozioSelezionato = nil
                }
            } message:{ Text("Lo scontrino è stato salvato con successo.") }
                .alert("Scontrino già presente", isPresented: $mostraAlertScontrino) {
                    Button("Procedi") {
                        dataManager.creazioneNuovoScontrino(scontrino: $scontrinoNuovo, nuoviProdotti: $prodottiNuovi, nuoveRigheScontrini: $righeScontrinoNuove, prodottiRiconosciuti: prodottiRilevati)
                    }
                    Button("Annulla", role: .cancel) {
                        DataManager.cancellaDati(immagineScontrino: $immagineScontrino,
                                                 scontrinoNuovo: $scontrinoNuovo,
                                                 prodottiNuovi: $prodottiNuovi,
                                                 righeScontrinoNuove: $righeScontrinoNuove,
                                                 prodottiRilevati: $prodottiRilevati,
                                                 sinonimiNuovi: $sinonimiNuovi)
                        negozioSelezionato = nil
                    }
                } message:{ Text("Lo stesso scontrino è già stato salvato. Vuoi comunque continuare?") }
                .alert("Per migliorare la lettura dello scontrino:", isPresented: $mostraAlertInfo) {
                    Button("OK", role: .cancel) {}
                } message:{ Text("1) Cercare di prendere solo gli elementi necessari, dall'indirizzo del supermercato alle informazioni nella parte inferiore (data e numero documento);\n2) Nel caso in cui lo scontrino sia troppo lungo, può convenire effettuare una foto dei soli articoli acquistati (da 'Descrizione - Iva - Prezzo' a 'Totale complessivo') ed aggiungere le informazioni sul supermercato manualmente;\n3) Se si abilita il riconoscimento automatico dello scontrino, utilizzare una superficie con un forte contrasto (per migliorarne la rilevazione), cercare di centrare lo scontrino il più possibile (per evitare che venga ritagliato troppo) e solo in questo caso provare ad effettuare foto da una distanza maggiore (non prendendo solo gli elementi necessari);\n4) Per scontrini molto grandi si consiglia l'utilizzo dell'iPhone e non dell'iPad. In alternativa si può salvare la foto e ritagliarla cercando di prendere solo lo scontrino").multilineTextAlignment(.leading) }
            
            
            
            
        }
    }
    
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /************************************************** View di supporto ****************************************/
    
    private var negozioHeader: some View {
        HStack {
            if let negozioSelezionato = negozioSelezionato {
                Image(negozioSelezionato.logo)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 50, height: 50)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.white, lineWidth: 2))
                    .shadow(radius: 3)
                
                Text(negozioSelezionato.rawValue)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.colore1)
                
                Spacer()
            }
        }
        .padding()
        .background(Color.colore4.opacity(0.2))
        .cornerRadius(15)
        .padding([.horizontal, .top], 20)
        
    }
    
    private var caricamentoView: some View {
        VStack {
            ProgressView()
                .scaleEffect(1.5)
                .padding(.bottom, 15)
            Text("Elaborazione dello scontrino")
                .font(.headline)
                .foregroundStyle(.colore4)
        }
        .frame(height: 120)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.9))
        .cornerRadius(15)
        .shadow(color: .gray.opacity(0.2), radius: 10, x: 0, y: 5)
        .padding([.horizontal, .bottom], 20)
    }
    
    private var sezioneConsigli: some View{
        HStack{
            Image(systemName: "info.circle")
                .font(.title3)
                .fontWeight(.bold)
            VStack(spacing: 0){
                Toggle(isOn: $ritagliaImmagine.animation()) {
                    HStack{
                        Text("ABILITA RICONOSCIMENTO AUTOMATICO")
                            .font(.caption)
                            .fontWeight(.bold)
                            .lineLimit(3)
                        Spacer()
                    }
                }
                HStack{
                    Text("Quando viene effettuata una foto assicuratevi che siano stati evidenziati tutti gli elementi dello scontrino. (Clicca qui per maggiori informazioni)")
                        .font(.caption2)
                        .onTapGesture(perform: {mostraAlertInfo = true})
                    Spacer()
                }
            }
        }
        .foregroundStyle(.colore5)
        .padding([.horizontal, .bottom], 30)
        
    }
    
    private func elaboraImmagine() {
        if immagineScontrino != nil {
            withAnimation {
                isProcessing = true
            }
            
            DispatchQueue.global(qos: .userInitiated).async {
                let s = ScansionaManager(immagineScontrino: $immagineScontrino, ritagliaImmagine: $ritagliaImmagine, errore: $errore, scontrinoNuovo: $scontrinoNuovo, prodottiRilevati: $prodottiRilevati, negozioSelezionato: $negozioSelezionato)
                s.gestisciImmagine()
                
                DispatchQueue.main.async {
                    if let scontrino = scontrinoNuovo {
                        if dataManager.scontrini.contains(where: {$0.negozio == scontrino.negozio && $0.numeroRicevuta == scontrino.numeroRicevuta && DataManager.comparaStringa(stringa1: $0.indirizzoNegozio, stringa2: scontrino.indirizzoNegozio) && $0.data == scontrino.data}) {
                            mostraAlertScontrino = true
                        } else {
                            dataManager.creazioneNuovoScontrino(scontrino: $scontrinoNuovo, nuoviProdotti: $prodottiNuovi, nuoveRigheScontrini: $righeScontrinoNuove, prodottiRiconosciuti: prodottiRilevati)
                        }
                    }
                    
                    withAnimation {
                        isProcessing = false
                    }
                }
            }
        }
    }
}

/****************************************************************************************************************/
/****************************************************************************************************************/
/****************************************************************************************************************/
/*********************************** Struct di supporto per la selezione iniziale ***************************/

struct SelezionaNegozioVIEW: View {
    let negozi: [Negozio] = [.Sole365, .Conad, .QuiDiscount]
    @Binding var negozioSelezionato: Negozio?
    
    var body: some View {
        VStack(spacing: 20) {
            HStack{
                Text("Seleziona Negozio")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.colore1)
                Spacer()
            }
            
            ForEach(negozi, id: \.self) { negozio in
                Button(action: {
                    withAnimation {
                        negozioSelezionato = negozio
                    }
                }) {
                    HStack {
                        Image(negozio.logo)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 60, height: 60)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.colore4, lineWidth: 2))
                        
                        Text(negozio.rawValue)
                            .font(.title3)
                            .fontWeight(.semibold)
                            .padding(.leading, 15)
                            .foregroundStyle(.colore4)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.colore4)
                            .font(.system(size: 20, weight: .bold))
                    }
                    .padding()
                    .background(Color.colore1)
                    .cornerRadius(15)
                    .shadow(color: .gray.opacity(0.2), radius: 5, x: 0, y: 2)
                }
                .buttonStyle(AnimazioniBottoni())
            }
        }
        .padding(.vertical, 15)
        .padding(.horizontal, 30)
        .background(Color.colore3.opacity(0.1))
        .cornerRadius(20)
    }
}

struct AnimazioniBottoni: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.easeInOut(duration: 0.2), value: configuration.isPressed)
    }
}


