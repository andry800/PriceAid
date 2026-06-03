import Foundation
import SwiftUI
import Vision

/**
 * Struct che serve per gestire il rilevamento delle informazioni dallo scontrino
 */
struct ScansionaManager {
    
    @Binding var immagineScontrino: UIImage?
    @Binding var ritagliaImmagine: Bool
    @Binding var errore: MessaggioErrore?
    
    @Binding var scontrinoNuovo: Scontrino?
    @Binding var prodottiRilevati: [ProdottoRiconosciuto]
    
    @Binding var negozioSelezionato: Negozio?
    
    
    
    /****************************************************************************************************************************/
    /****************************************************************************************************************************/
    /****************************************************************************************************************************/
    /************************************************** 1) Strutture dati di supporto ****************************************/
    
    
    /**
     * Struttura dati utilizzata per incapsulare il testo riconosciuto con
     * le rispettive coordinate date dalla boundingBox
     */
    private struct TestoRiconosciuto {
        let testo: String
        let boundingBox: CGRect
    }
    
    /**
     * Struttura dati utilizzata per incapsulare temporaneamente
     * i prodotti riconosciuti, realizzata tramite classe poichè bisogna modificarla
     */
    class ProdottoRiconosciuto: Equatable {
        
        static func == (lhs: ScansionaManager.ProdottoRiconosciuto, rhs: ScansionaManager.ProdottoRiconosciuto) -> Bool {
            return (
                DataManager.comparaStringa(stringa1:lhs.nome, stringa2: rhs.nome) && lhs.prezzo == rhs.prezzo
            )
        }
        
        let nome: String
        var prezzo: Double
        var quantita: Int
        
        init(nome: String, prezzo: Double, quantita: Int = 1) {
            self.nome = nome
            self.prezzo = prezzo
            self.quantita = quantita
        }
        
        func aumenta(){
            quantita+=1
        }
        
    }
    
    
    /************************************************** 1) Strutture dati di supporto ****************************************/
    /****************************************************************************************************************************/
    /****************************************************************************************************************************/
    /****************************************************************************************************************************/
    /************************************* 2) Funzioni per la gestione e l'analisi dell'immagine ***************************/
    
    /**
     * Funzione che, dopo l'inserimento dell'immagine, si occupa di processarla,
     * ricavandone il testo e tutte le informazioni
     *
     */
    func gestisciImmagine() {
        
        guard let immagine = immagineScontrino else {
            return
        }
        
        prodottiRilevati = []
        
        if ritagliaImmagine {
            // Ritaglio automatico dell'immagine
            if let immagineRitagliata = ritagliaImmagine(immagine) {
                immagineScontrino = immagineRitagliata
            } else {
                DispatchQueue.main.async {
                    errore = MessaggioErrore(message: "Impossibile ritagliare l'immagine automaticamente")
                }
                return
            }
            
        }
        
        guard var cgImage = immagineScontrino!.cgImage else {
            DispatchQueue.main.async {
                errore = MessaggioErrore(message: "Impossibile processare l'immagine")
            }
            return
        }
        
        // Controllo e normalizzazione dell'orientamento
        cgImage = normalizzaOrientamentoImmagine(cgImage)
        
        let handlerRichiesta = VNImageRequestHandler(cgImage: cgImage, orientation: .up, options: [:])
        let richiesta = VNRecognizeTextRequest { (richiesta, errore) in
            riconoscimentoTesto(richiesta: richiesta, error: errore  )
        }
        
        richiesta.revision = VNRecognizeTextRequestRevision3
        richiesta.recognitionLanguages = ["it_IT", "en_US"]
        richiesta.recognitionLevel = .accurate
        richiesta.automaticallyDetectsLanguage = true
        richiesta.usesLanguageCorrection = true
        
        do {
            try handlerRichiesta.perform([richiesta])
        } catch {
            DispatchQueue.main.async {
                errore = MessaggioErrore(message: "Errore nel riconoscimento del testo: \(error.localizedDescription)")
            }
        }
    }
    
    
    /**
     * Funzione che gestisce l'orientamento dell'immagine
     *
     */
    private func normalizzaOrientamentoImmagine(_ cgImage: CGImage) -> CGImage {
        guard let orientazione = determinaOrientazioneImmagine() else {
            return ruotaImmagine(cgImage, rotazione: .right)
        }
        
        return ruotaImmagine(cgImage, rotazione: orientazione)
    }
    
    private func determinaOrientazioneImmagine() -> CGImagePropertyOrientation? {
        guard let immagineScontrino = immagineScontrino else { return nil }
        
        if let imageData = immagineScontrino.jpegData(compressionQuality: 1.0),
           let source = CGImageSourceCreateWithData(imageData as CFData, nil),
           let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [String: Any],
           let orientation = properties[kCGImagePropertyOrientation as String] as? UInt32 {
            return CGImagePropertyOrientation(rawValue: orientation)
        }
        
        return nil
    }
    
    private func ruotaImmagine(_ immagine: CGImage, rotazione: CGImagePropertyOrientation) -> CGImage {
        let ciImage = CIImage(cgImage: immagine)
        let ruotata = ciImage.oriented(rotazione)
        let context = CIContext(options: nil)
        guard let cgImage = context.createCGImage(ruotata, from: ruotata.extent) else {
            return immagine
        }
        return cgImage
    }
    

    /**
     * Funzione che gestisce il riconoscimento del testo
     *
     */
    private func riconoscimentoTesto(richiesta: VNRequest, error: Error? ) {
        
        if let error = error {
            errore = MessaggioErrore(message: "Errore nel riconoscimento del testo: \(error.localizedDescription)")
            return
        }
        
        guard let osservazioni = richiesta.results as? [VNRecognizedTextObservation] else {
            errore = MessaggioErrore(message: "Nessun testo riconosciuto")
            return
        }
        
        var testoRiconosciuto: [TestoRiconosciuto] = []
        
        testoRiconosciuto = osservazioni.compactMap { osservazione in
            guard let candidato = osservazione.topCandidates(1).first else { return nil }
            return TestoRiconosciuto(testo: candidato.string, boundingBox: osservazione.boundingBox)
        }
        parseTestoRiconosciuto(testoRiconosciuto: testoRiconosciuto)
        immagineScontrino = evidenziaTesto(immagineScontrino!, observations: osservazioni)
        
    }
    
    /**
     * Funzione che evidenzia, con dei rettangoli verdi, le parole lette dall'immagine.
     */
    private func evidenziaTesto(_ immagine: UIImage, observations: [VNDetectedObjectObservation]) -> UIImage {
        var trasformazione = CGAffineTransform.identity
            .scaledBy(x: 1, y: -1)
            .translatedBy(x: 1, y: -immagine.size.height)
        trasformazione = trasformazione.scaledBy(x: immagine.size.width, y: immagine.size.height)
        
        UIGraphicsBeginImageContextWithOptions(immagine.size, true, 0.0)
        let contesto = UIGraphicsGetCurrentContext()
        
        immagine.draw(in: CGRect(origin: .zero, size: immagine.size))
        contesto?.saveGState()
        
        contesto?.setLineWidth(2)
        contesto?.setLineJoin(CGLineJoin.round)
        contesto?.setStrokeColor(UIColor.black.cgColor)
        contesto?.setFillColor(red: 0, green: 1, blue: 0, alpha: 0.3)
        
        observations.forEach { observation in
            let confini = observation.boundingBox.applying(trasformazione)
            contesto?.addRect(confini)
        }
        
        contesto?.drawPath(using: CGPathDrawingMode.fillStroke)
        contesto?.restoreGState()
        let immagineEvidenziata = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return immagineEvidenziata!
    }
    
    /**
     * Funzione che ritaglia l'immagine se possibile
     */
    private func ritagliaImmagine(_ immagine: UIImage) -> UIImage? {
        guard let cgImage = immagine.cgImage else { return nil }
        
        // Salva l'orientamento originale
        let orientazioneOriginale = immagine.imageOrientation
        
        let richiesta = VNDetectRectanglesRequest()
        
        // Parametri per richiesta
        richiesta.minimumAspectRatio = 0.2
        richiesta.maximumAspectRatio = 1.0
        richiesta.maximumObservations = 1
        
        let handler = VNImageRequestHandler(cgImage: cgImage, orientation: .up, options: [:])
        
        do {
            try handler.perform([richiesta])
            
            guard let result = richiesta.results?.first as? VNRectangleObservation else {
                // Si ritorna l'immagine originale se non viene rilevato alcun rettangolo (scontrino)
                return immagine
            }
            
            // si aggiunge un margine alla foto ritagliata
            let margine: CGFloat = 0.02
            let espansione = CGRect(
                x: max(0, result.boundingBox.minX - margine),
                y: max(0, result.boundingBox.minY - margine),
                width: min(1 - result.boundingBox.minX, result.boundingBox.width + 2 * margine),
                height: min(1 - result.boundingBox.minY, result.boundingBox.height + 2 * margine)
            )
            
            // Si trovano i punti estremi del rettangolo (scontrino)
            let topLeft = CGPoint(x: espansione.minX * CGFloat(cgImage.width),
                                  y: (1 - espansione.maxY) * CGFloat(cgImage.height))
            let topRight = CGPoint(x: espansione.maxX * CGFloat(cgImage.width),
                                   y: (1 - espansione.maxY) * CGFloat(cgImage.height))
            let bottomLeft = CGPoint(x: espansione.minX * CGFloat(cgImage.width),
                                     y: (1 - espansione.minY) * CGFloat(cgImage.height))
            let bottomRight = CGPoint(x: espansione.maxX * CGFloat(cgImage.width),
                                      y: (1 - espansione.minY) * CGFloat(cgImage.height))
            
            let ciImage = CIImage(cgImage: cgImage)
            
            let perspectiveCorrection = CIFilter(name: "CIPerspectiveCorrection")!
            perspectiveCorrection.setValue(ciImage, forKey: kCIInputImageKey)
            perspectiveCorrection.setValue(CIVector(cgPoint: topLeft), forKey: "inputTopLeft")
            perspectiveCorrection.setValue(CIVector(cgPoint: topRight), forKey: "inputTopRight")
            perspectiveCorrection.setValue(CIVector(cgPoint: bottomLeft), forKey: "inputBottomLeft")
            perspectiveCorrection.setValue(CIVector(cgPoint: bottomRight), forKey: "inputBottomRight")
            
            guard let immagineOutput = perspectiveCorrection.outputImage else { return immagine }
            
            let contesto = CIContext(options: nil)
            guard var cgImageOutput = contesto.createCGImage(immagineOutput, from: immagineOutput.extent) else { return immagine }
            
            cgImageOutput = ruotaImmagine(cgImageOutput, rotazione: .downMirrored)
            
            let immagineRitagliata = UIImage(cgImage: cgImageOutput, scale: immagine.scale, orientation: orientazioneOriginale)
            return immagineRitagliata
            
        } catch {
            print("Errore nel rilevamento del rettangolo: \(error)")
            return immagine
        }
    }
    
    /************************************* 2) Funzioni per la gestione e l'analisi dell'immagine ***************************/
    /****************************************************************************************************************************/
    /****************************************************************************************************************************/
    /****************************************************************************************************************************/
    /********************************************* 3) Funzioni per l'analisi del testo ***************************************/
    
    /**
     * Funzione che effettua il riconoscimento delle informazioni dallo scontrino (parsing)
     *
     */
    private func parseTestoRiconosciuto(testoRiconosciuto: [TestoRiconosciuto]) {
        guard let negozioSelezionato = negozioSelezionato else {
            errore = MessaggioErrore(message: "Nessun negozio selezionato")
            return
        }
        
        guard !testoRiconosciuto.isEmpty else {
            errore = MessaggioErrore(message: "Nessun testo riconosciuto")
            return
        }
        
        /** ** Inizializzazione variabili ** */
        
        /* Variabili d'appoggio per memorizzare i dati letti */
        // Scontrino
        var indirizzoNegozio = ""
        var data = Date()
        var numeroRicevuta = ""
        
        // Variabile che serve per memorizzare la quantità nel caso di articoli multipli
        var quantitaMultipla: Int = 0
        
        /* Variabili di supporto per controllare il ciclo */
        var elementoScontrino = false // Variabile che permette di capire se siamo nella sezione degli acquisti dello scontrino
        var jump = 0 // Ci permette di saltare gli elementi una volta utilizzati
        
        // Array che contiene prefissi comuni per gli indirizzi
        let tipiIndirizzo = ["via", "viale", "corso", "piazza", "piazzale", "largo", "vicolo", "strada", "lungomare", "lungotevere", "contrada", "località"]
        
        
        /** ** Preparazione testo ** */
        let righeLette  = preparaTestoPerAnalisi(testoRiconosciuto)
        
        
        /** ** Analisi testo ** */
        for riga in righeLette{
            for (index, text) in riga.enumerated() {
                
                // Riconoscimento dell'indirizzo del supermercato
                if !elementoScontrino && tipiIndirizzo.contains(where: { text.testo.lowercased().starts(with: $0) }) {
                    indirizzoNegozio = text.testo
                }
                
                // Riconoscimento del numero dello scontrino
                else if text.testo.lowercased().contains("documento n.") || text.testo.lowercased().contains("documento n") {
                    
                    if text.testo.lowercased().contains("documento n.") {
                        numeroRicevuta = text.testo.lowercased().replacingOccurrences(of: "documento n.", with: "")
                    }
                    else if text.testo.lowercased().contains("documento n") {
                        numeroRicevuta = text.testo.lowercased().replacingOccurrences(of: "documento n", with: "")
                    }
                    
                }
                
                // Riconoscimento della data dello scontrino
                else if text.testo.range(of: #"^\d{2}-\d{2}-\d{4} \d{2}:\d{2}$"#, options: .regularExpression) != nil {
                    let dateFormatter = DateFormatter()
                    dateFormatter.dateFormat = "dd-MM-yyyy HH:mm"
                    data = dateFormatter.date(from: text.testo) ?? Date()
                }
                
                // Riconoscimento dell'importo totale
                else if text.testo.lowercased() == "totale complessivo" {
                    elementoScontrino = false
                }
                
                // Per evitare ripetizioni, se è stata già riconosciuta una riga si saltano gli elementi considerati
                else if jump > 0 {
                    jump-=1
                }
                
                // Quando si riconosce che una riga rappresenta la quantità, si memorizza la quantità in una variabile quantitaMultipla in quanto al prossimo ciclo sarà necessaria quando si leggerà la riga dell'articolo multiplo
                else if index == 0, text.testo.range(of: #"^\d+ x"#, options: .regularExpression) != nil {
                    if let x = text.testo.split(separator: "x").first?.description,  let quantita = convertiStringToInt(x){
                            quantitaMultipla = quantita
                    }
                }
                
                // Analisi di una riga dello scontrino
                else if elementoScontrino && index + 2 < riga.count {
                    
                    // Array di questi 3 elementi e ordinati in base alla x
                    var riga = [text, riga[index + 1], riga[index + 2]]
                    riga = riga.sorted { $0.boundingBox.origin.x < $1.boundingBox.origin.x }
                    
                    let nome = riga[0].testo
                    var iva = riga[1].testo
                    let prezzo = riga[2].testo
                    
                    // Se l'IVA è EE* vuol dire che è uguale allo 0%
                    if iva == "EE*" {
                        iva = "0%"
                    }
                    
                    // Verifica di dati corretti
                    if isIVA(iva) && convertibileInNumber(prezzo) && !isIVA(nome) && !convertibileInNumber(nome) {
                        
                        if let prezzo = convertiStringToDouble(prezzo) {
                            
                            if prezzo > 0 {
                                
                                var nuovo: ProdottoRiconosciuto?
                                
                                // Se abbiamo letto la riga che conteneva la quantita prima, allora la consideriamo.
                                if quantitaMultipla != 0 {
                                    nuovo = ProdottoRiconosciuto(nome: nome, prezzo: prezzo/Double(quantitaMultipla), quantita: quantitaMultipla)
                                    quantitaMultipla = 0
                                }
                                else {
                                    nuovo = ProdottoRiconosciuto(nome: nome, prezzo: prezzo)
                                }
                                
                                
                                for pR in  prodottiRilevati {
                                    if (nuovo != nil) && nuovo! == pR {
                                        pR.aumenta()
                                        nuovo = nil
                                    }
                                }
                                
                                if let nuovo = nuovo {
                                    prodottiRilevati.append(nuovo)
                                }
                            } else {
                                
                                // In questo caso vuol dire che, essendo il prezzo negativo, è uno sconto da applicare all'ultimo prodotto aggiunto
                                let prodottoDaScontare = prodottiRilevati.last
                                prodottoDaScontare?.prezzo += (prezzo / Double(prodottoDaScontare?.quantita ?? 1))
                                
                            }
                            
                        }
                        
                        jump = 2
                        
                    } else if quantitaMultipla != 0 {
                        quantitaMultipla = 0
                    }
                } else if text.testo.lowercased().contains("descrizione") || text.testo.lowercased() == "iva" || text.testo.lowercased().contains("prezzo(€)"){
                    
                    elementoScontrino = true
                    
                } else if quantitaMultipla != 0 {
                    quantitaMultipla = 0
                }
            }
        }
        
        scontrinoNuovo = Scontrino(nome: "Temporaneo", numeroRicevuta: numeroRicevuta, immagine: immagineScontrino!, negozio: negozioSelezionato, indirizzoNegozio: indirizzoNegozio, data: data)
        
    }
    
    /**********************************************  3) Funzioni per l'analisi del testo ************************************************/
    /**************************************************************************************************************************************/
    /**************************************************************************************************************************************/
    /**************************************************************************************************************************************/
    /*************************************** 4) Funzioni per la preparazione del testo all'analisi  *********************************/
    
    
    
    /**
     * Questa funzione serve a prepare il testo per l'analisi.
     * Raggruppa il testo in righe e effettua una prima analisi per riordinarle
     *
     */
    private func preparaTestoPerAnalisi(_ testoRiconosciuto: [TestoRiconosciuto]) -> [[TestoRiconosciuto]] {
        
        // Si ordina il testo riconosciuto in base alla posizione verticale
        let testoOrdinato = testoRiconosciuto.sorted { $0.boundingBox.midY > $1.boundingBox.midY  }
        
        // Si divide il testo per righe
        var righeLette = raggruppaTestoInRighe(testoOrdinato)
        
        
        var inizioRigheElementi : Int = 0
        var fineRigheElementi : Int = righeLette.count
        
        // Si analizza ogni riga
        for i in 0..<righeLette.count {
            righeLette[i] = analizzaRiga(righeLette[i])
            
            // Si cerca il punto di inizio delle righe scontrino
            for elemento in righeLette[i] {
                if elemento.testo.lowercased().contains("descrizione") || elemento.testo.lowercased() == "iva" || elemento.testo.lowercased().contains("prezzo(€)"){
                    
                    inizioRigheElementi = i+1
                    
                } else if elemento.testo.lowercased() == "totale complessivo" {
                    
                    fineRigheElementi = i
                    
                }
            }
        }
        
        if inizioRigheElementi > fineRigheElementi {
            inizioRigheElementi = 0
            fineRigheElementi = righeLette.count
        }
        // Si cerca di riunire righe separate dalla lettura
        let righe = unisciRighe(righeLette, inizioRigheElementi: inizioRigheElementi, fineRigheElementi: fineRigheElementi)
        
        return righe
        
    }
    
    
    
    /**
     * Questa funzione serve a raggruppare il testo riconosciuto in righe.
     * Una volta raggruppato il testo in righe, diventa molto più semplice effettuare l'analisi.
     *
     */
    private func raggruppaTestoInRighe(_ testoOrdinato: [TestoRiconosciuto]) -> [[TestoRiconosciuto]] {
        
        // Si calcola la distanza media tra le righe
        var distanzaTotale = 0.0
        var countDistanza = 0
        for i in 1..<testoOrdinato.count {
            let distanza = testoOrdinato[i-1].boundingBox.midY - testoOrdinato[i].boundingBox.midY
            if distanza > 0 {
                distanzaTotale += Double(distanza)
                countDistanza += 1
            }
        }
        let distanzaMedia = distanzaTotale / Double(countDistanza)
        
        
        var righeLette: [[TestoRiconosciuto]] = []
        var rigaCorrente: [TestoRiconosciuto] = [testoOrdinato[0]]
        
        // Si raggruppare il testo in righe
        for i in 1..<testoOrdinato.count {
            let distanza = testoOrdinato[i-1].boundingBox.midY - testoOrdinato[i].boundingBox.midY
            // Si usa una soglia del 73% della distanza media per raggruppare in righe
            if Double(distanza) > distanzaMedia * 0.73 {
                righeLette.append(rigaCorrente)
                rigaCorrente = []
            }
            rigaCorrente.append(testoOrdinato[i])
        }
        
        if !rigaCorrente.isEmpty {
            righeLette.append(rigaCorrente)
        }
        
        return righeLette
        
    }
    
    
    /**
     * Funzione che effettua una prima analisi della riga
     *
     */
    private func analizzaRiga(_ rigaLetta: [TestoRiconosciuto]) -> [TestoRiconosciuto]{
        
        // Si ordina la riga in base alla posizione sull'asse X
        let rigaOrdinata = rigaLetta.sorted { $0.boundingBox.origin.x < $1.boundingBox.origin.x }
        
        // Si cerca di unire due testi vicini che potrebbero essere stati letti separatamente
        let rigaUnita = unisciTestiVicini(rigaOrdinata)
        
        // Si cerca di separare un testo che potrebbe essere stato letto insieme all'IVA
        let rigaSeparata = separaNomeArticoloEIVA(rigaUnita)
        
        return rigaSeparata
        
    }
    
    /**
     * Funzione che unisce due testi vicini. Risolve un problema comune del riconoscimento
     * del testo che causa la "divisione" del nome di un articolo in due testi diversi nonostante
     * facciano parte dello stesso contesto.
     *
     */
    private func unisciTestiVicini(_ riga: [TestoRiconosciuto]) -> [TestoRiconosciuto] {
        guard !riga.isEmpty else { return [] }
        
        // Si salta se si tratta della riga di descrizione delle colonne
        for elemento in riga {
            if elemento.testo.lowercased() == "descrizione" || elemento.testo.lowercased() == "iva" || elemento.testo.lowercased() == "prezzo (€)" {
                return riga
            }
        }
        
        var testoUnito: [TestoRiconosciuto] = []
        var testoCorrente = riga[0]
        
        for i in 1..<riga.count {
            let prossimoTesto = riga[i]
            
            // Distanza tra le due boundingBox
            let distanza = prossimoTesto.boundingBox.origin.x - (testoCorrente.boundingBox.origin.x + testoCorrente.boundingBox.width)
            
            // Se
            // - è minore della soglia data dalla larghezza media di un carattere moltiplicata per 2
            // - il secondo elemento non è l'IVA
            // allora si uniscono i due testi
            let mediaLarghezzaCarattere = (testoCorrente.boundingBox.width / CGFloat(testoCorrente.testo.count) +
                                           prossimoTesto.boundingBox.width / CGFloat(prossimoTesto.testo.count)) / 2
            
            if distanza <= 2 * mediaLarghezzaCarattere && !isIVA(prossimoTesto.testo){
                let testoNuovo = testoCorrente.testo + " " + prossimoTesto.testo
                let nuovaBoundingBox = testoCorrente.boundingBox.union(prossimoTesto.boundingBox)
                testoCorrente = TestoRiconosciuto(testo: testoNuovo, boundingBox: nuovaBoundingBox)
                
            } else {
                testoUnito.append(testoCorrente)
                testoCorrente = prossimoTesto
            }
        }
        
        testoUnito.append(testoCorrente)
        
        return testoUnito
        
    }
    
    /**
     * Funzione che si occupa di separare nome dell'articolo e IVA nel caso in cui fossero state considerate come un unico TestoRiconosciuto
     */
    /*
     Un problema comune è che nome dell'articolo e iva vengano riconosciuti e messi in un unico testo, mentre normalmente dovrebbero essere riconosciuti e considerati come due testi separati (con una propria boundingBox per ognuno).
     Per questo motivo si va a controllare con un ciclo for ogni riga richiamando la funzione separaNomeArticoloEIVA, che si occuperà di dividere, se necessario, il nome dell'articolo dall'IVA.
     */
    private func separaNomeArticoloEIVA(_ riga: [TestoRiconosciuto]) -> [TestoRiconosciuto] {
        
        var rigaModificata = riga
        
        var i = 0
        while i < rigaModificata.count {
            let elemento = rigaModificata[i]
            let testo = elemento.testo
            let componenti = testo.split(separator: " ")
            
            if let ultimaParola = componenti.last, isIVA(ultimaParola.description) { //ultimaParola.hasSuffix("%") {
                // Si separa il nome dell'articolo dall'IVA
                let ivaElemento = String(ultimaParola)
                let nomeArticoloElemento = componenti.dropLast().joined(separator: " ")
                
                if !nomeArticoloElemento.isEmpty {
                    // Si crea un oggetto TestoRiconosciuto per il nome dell'articolo e uno per l'IVA (che avrà la stessa boundingBox ma spostata a destra)
                    let nomeArticolo = TestoRiconosciuto(testo: nomeArticoloElemento, boundingBox: elemento.boundingBox)
                    
                    var boundingBoxIVA = elemento.boundingBox
                    boundingBoxIVA.origin.x += boundingBoxIVA.width / 2
                    let iva = TestoRiconosciuto(testo: ivaElemento, boundingBox: boundingBoxIVA)
                    
                    // Si aggiunge il nome dell'articolo e l'IVA alla lista di elementi della riga
                    rigaModificata.insert(nomeArticolo, at: i)
                    rigaModificata.insert(iva, at: i + 1)
                    
                    // Si rimuove l'elemento originale
                    rigaModificata.remove(at: i + 2)
                    
                    // Si aggiorna l'indice per passare all'elemento successivo
                    i += 2
                } else {
                    i += 1
                }
            } else {
                i += 1
            }
        }
        
        return rigaModificata
        
    }
    
    
    
    /**
     * Funzione che unisce due righe vicine se entrambe non hanno abbastanza elementi.
     * Cerca di risolvere i casi in cui una riga venga spezzata
     *
     */
    private func unisciRighe(_ righe: [[TestoRiconosciuto]], inizioRigheElementi inizio: Int, fineRigheElementi fine: Int) -> [[TestoRiconosciuto]] {
        
        var righeComplete:[[TestoRiconosciuto]] = []
        
        // Si copiano le righe precedenti agli elementi dello scontrino
        for i in 0..<inizio {
            if i < righe.count {
                righeComplete.append(righe[i])
            }
        }
        
        var skip = false // Per saltare solo il controllo (Riga successiva già di 3 elementi, si può aggiungere direttamente)
        var append = true // Capire se si può aggiungere o meno la rigaCorrente
        var skipNextAppend = false // Per saltare il controllo e l'aggiunta (evita duplicati quando unisci righe)
        
        // Si cerca di unire le righe degli elementi inutilizzabili
        for i in  inizio..<fine {
            var rigaCorrente = righe[i]
            
            if skipNextAppend {
                append = false
                skipNextAppend = false
            } else if !skip && i+1 < righe.count  {
                
                let rigaSuccessiva = righe[i+1]
                
                if rigaSuccessiva.count >= 3 {
                    skip = true
                } else if rigaCorrente.count < 3 {
                    
                    if rigaCorrente[0].testo.range(of: #"^\d+ x"#, options: .regularExpression) == nil {
                        for j in 0..<rigaSuccessiva.count {
                            rigaCorrente.append(rigaSuccessiva[j])
                            skipNextAppend = true
                        }
                    }
                    
                }
                
                
            } else {
                skip = false
            }
            
            if append {
                righeComplete.append(rigaCorrente)
            } else {
                append = true
            }
            
        }
        
        
        // Si copiano le righe successive agli elementi dello scontrino
        if fine < righe.count{
            for i in fine..<righe.count {
                righeComplete.append(righe[i])
            }
        }
        
        return righeComplete
        
    }
    
    
    
    
    
    /*************************************** 4)  Funzioni per la preparazione del testo all'analisi  *********************************/
    /************************************************************************************************************************************/
    /************************************************************************************************************************************/
    /************************************************************************************************************************************/
    /***************************************** 5) Funzioni di supporto ai controlli nella lettura  ****************************************/
    
    /**
     * Funzione che permette di capire se una stringa rappresenta un numero nel formato specificato.
     * Se non viene specificato il formato controlla se Double
     * Prevede come modello sia quello inglese che quello locale, il metodo utilizzato nella
     * posizione dell'utente.
     *
     */
    private func convertibileInNumber(_ p: String, numberStyle: NumberFormatter.Style = .decimal) -> Bool {
        
        let value = formattaStringForNumber(p)

        let formatterLocale = NumberFormatter()
        formatterLocale.locale = Locale.current
        formatterLocale.numberStyle = numberStyle
        
        let formatterUS = NumberFormatter()
        formatterUS.locale = Locale(identifier: "en_US_POSIX")
        formatterUS.numberStyle = numberStyle
        
        if let _ = formatterLocale.number(from: value) {
            return true
        } else if let _ = formatterUS.number(from: value) {
            return true
        }
        
        return false
        
    }
    
    
    /**
     * Funzione che permette di ottenere un double da una stringa.
     * Elimina gli spazi, sostituisce la , con il . ed effettua la conversione
     *
     */
    private func convertiStringToDouble(_ p: String) -> Double? {
        
        let value = formattaStringForNumber(p)
        if convertibileInNumber(value){
            return Double(value)
        }
        
        return nil
        
    }
    /**
     * Funzione che permette di ottenere un Int da una stringa.
     * Elimina gli spazi ed effettua la conversione
     *
     */
    private func convertiStringToInt(_ p: String) -> Int? {
        
        let value = formattaStringForNumber(p)
        if convertibileInNumber(value, numberStyle: NumberFormatter.Style.none){
            return Int(value)
        }
        
        return nil
        
    }
    
    /**
     * Funzione che permette di formattare la stringa inserita in modo da riconoscere un numero se possibile
     */
    private func formattaStringForNumber(_ p: String) -> String {
        
        return p.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: ",", with: ".").replacingOccurrences(of: "..", with: ".")
        
    }
    
    
    /**
     * Controlla se la stringa inserita è un valore dell'IVA, riconoscibile dalla percentuale
     */
    private func isIVA(_ i: String) -> Bool {
        
        if i.hasSuffix("%") {
            var string = i
            string.removeLast()
            return convertibileInNumber(string)
        }
        
        return false
        
    }
}

