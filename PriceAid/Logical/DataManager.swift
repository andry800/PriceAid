import Foundation
import SwiftUI
import SwiftData

@Model
final class DataManager: ObservableObject{
    
    var scontrini: [Scontrino]  = []
    var righeScontrini: [RigaScontrino]  = []
    var prodotti: [Prodotto]  = []
    var sinonimi: [Sinonimo] = []


    init(scontrini: [Scontrino] = [], righeScontrini: [RigaScontrino] = [], prodotti: [Prodotto] = [], sinonimi: [Sinonimo] = []) {
        Scontrino.creaDirectory()
        Prodotto.creaDirectory()
        
        self.scontrini = scontrini
        self.righeScontrini = righeScontrini
        self.prodotti = prodotti
        self.sinonimi = sinonimi
    }
        

    
    /********************************************************************************************************************************************/
    /********************************************************************************************************************************************/
    /********************************************************************************************************************************************/
    /*************************************************** 1) Funzioni per la gestione dei dati  ***********************************************/
    
    
    func pulisciData(){
        for i in 0..<(scontrini.count){
            scontrini[i].eliminaImmagineScontrino()
        }
        for i in 0..<(prodotti.count){
            prodotti[i].eliminaImmagineProdotto()
        }
        scontrini = []
        righeScontrini = []
        prodotti = []
        sinonimi = []
    }
    
    
    /********************************************************** 1) Funzioni per la gestione della  dei dati  **********************************************/
    /**********************************************************************************************************************************************************/
    /**********************************************************************************************************************************************************/
    /**********************************************************************************************************************************************************/
    /************************************************** 2) Funzioni di supporto per la gestione delle strutture dati  ************************************/
    
    
    /******************************************************************/
    /******************************************************************/
    /************************1)  Generali **************************/
    
    /**
     * Funzione che prende un'array e un UUID e restituisce l'elemento dell''aray con
     * quell'UUID (se presente)
     *
     */
    static func getIndexByUUID(arr: Array<any Identifiable>, id: UUID) -> (Array.Index)? {
        return arr.firstIndex(where: { $0.id as! UUID  == id })
    }
    
    /**
     * Funzione che prende un'array e un UUID e restituisce l'elemento dell''aray con
     * quell'UUID (se presente)
     *
     */
    static func getElementByUUID(arr: Array<any Identifiable>, id: UUID) -> (any Identifiable)? {
        for element in arr {
            if element.id as! UUID == id {
                return element
            }
        }
        return nil
    }
    
    /**
     * Funzione che prende una stringa, rimuove gli spazi iniziali e finali.
     *
     */
    static func rimuoviSpazi(_ stringa:String) -> String {
        var s = stringa
        while s.hasPrefix(" "){
            s.removeFirst()
        }
        while s.hasSuffix(" "){
            s.removeLast()
        }
        return s
    }
    /**
     * Funzione che prende una stringa, rimuove gli spazi iniziali e finali e la rende minuscola
     *
     */
    static func correggiString(_ s:String) -> String {
        return DataManager.rimuoviSpazi(s).lowercased()
    }
    /**
     * Funzione che compara due stringhe dopo averle corrette
     *
     */
    static func comparaStringa(stringa1: String, stringa2: String) -> Bool {
        return DataManager.correggiString(stringa1) == DataManager.correggiString(stringa2)
    }
    
    
    /******************************************************************/
    /******************************************************************/
    /*********************** 2)  get casi comuni *******************/
    
    
    /**
     * Funzione che prende uno scontrino e un prodotto e restituisce le righeScontrino
     * che li metteno in relazione (se presente)
     *
     */
    func getRigheScontrino(scontrino s: Scontrino, prodotto p: Prodotto) -> [RigaScontrino]{
        var res :[RigaScontrino] = []
        
        for r in righeScontrini{
            if r.prodotto == p.id && r.scontrino == s.id {
                res.append(r)
            }
        }
        
        return res
        
    }
    
    /**
     * Funzione che prende una stringa che rappresenta il nome di un prodotto e restituisce una stringa che
     * rappresenta il sinonimo da utilizzare per un prodotto salvato precedentemente(se presente)
     *
     */
    func getSinonimoProdotto(nome: String) -> String?{
        for s in sinonimi{
            if DataManager.comparaStringa(stringa1: s.nomeVecchio, stringa2: nome) {
                return s.nomeNuovo
            }
        }
        return nil
    }
    
    
    
    /************************************************************************/
    /************************************************************************/
    /*******************3)  Controlli  quando si aggiunge ***************/
    
    
    /**
     * Genera un nome valido per uno scontrino. Un nome è valido se non è presente nell'array
     */
    func generaNomeScontrinoValido() -> String {
         let nomiPresenti = scontrini.map{DataManager.correggiString($0.nome)}
         var nuovoNome: String
         
         // Controlliamo se ci sono nomi che nel frattempo si sono liberati
        for i in 0...scontrini.count {
             let nomePotenziale = "Scontrino_\(i+1)"
             if !nomiPresenti.contains(DataManager.correggiString(nomePotenziale)) {
                 return nomePotenziale
             }
         }
         
         var i = scontrini.count+1
         // Dovrebbe essere già stato trovato un nome disponibilie, però in ogni caso viene effettuato
         // il controllo per evitare di sovrascrivere
         repeat {
             nuovoNome = "Scontrino_\(i)"
             i += 1
         } while nomiPresenti.contains(nuovoNome)
         return nuovoNome
     }
    
    /**
     * Funzione che permette di aggiungere i sinonimi effettuando tutti i controlli
     */
    func aggiungiSinonimo(vecchio v: String, nuovo n: String) {
        
        var aggiungere = true
        
        let vecchio = DataManager.rimuoviSpazi(v)
        let nuovo = DataManager.rimuoviSpazi(n)
        
        if vecchio == nuovo {
            return
        }
        
        for i in 0..<(sinonimi.count) {
            
            /*
             * Controllo se era già presente una relazione per questo nome, se già presente
             * modifico solo il nome nuovo.
             *
             * (Succede solo se l'utente ha messo un nome vecchio non eliminado il sinonimo e lo vuole modificare
             * ES c'è a --> b, inserisco a --> c. aggiorno b in c)
             */
            if DataManager.comparaStringa(stringa1: sinonimi[i].nomeVecchio, stringa2: vecchio) {
                sinonimi[i].setNomeVecchio(nomeVecchio: vecchio) // Per avere maiuscole e minuscole aggiornate all'ultima versione
                sinonimi[i].setNomeNuovo(nomeNuovo: nuovo)
                aggiungere = false
            }
            
            /*
             * Controllo se era già presente una relazione da questo nome, se già presente
             * collego il nome vecchio da aggiungere direttamente al nome nuovo
             * (ES  se c'è a --> b, e voglio inserire c --> a, inserirò c --> b, non c --> a)
             */
            if DataManager.comparaStringa(stringa1:  sinonimi[i].nomeVecchio, stringa2: nuovo) {
                if !DataManager.comparaStringa(stringa1:  sinonimi[i].nomeNuovo, stringa2: vecchio) {
                    sinonimi.append(Sinonimo(nomeVecchio: vecchio, nomeNuovo: sinonimi[i].nomeNuovo))
                    aggiungere = false
                }
                // Non viene rimosso per poter effettuare l'if successivo che lo eliminerà
            }
            
            /**
             * Controllo se il nomeVecchio era il risultato di una modifica.
             * In questo caso modifico la corrispondenza cosi da essere diretta
             * (ES nome1 --> nome2, ora inseriamo nome2 --> nome3, quindi modifico precedente con nome1 -->nome3)
             */
            if DataManager.comparaStringa(stringa1:  sinonimi[i].nomeNuovo, stringa2: vecchio) {
                if !DataManager.comparaStringa(stringa1:  sinonimi[i].nomeVecchio, stringa2: nuovo) {
                    sinonimi[i].setNomeNuovo(nomeNuovo: nuovo)
                } else {
                    sinonimi.remove(at: i)
                }
            }
        }
        
        if aggiungere {
            sinonimi.append(Sinonimo(nomeVecchio: vecchio, nomeNuovo: nuovo))
        }
        
        
        
        
    }
    
    /******************************************************************/
    /******************************************************************/
    /***************** 4)  Controlli nome esistente ***************/
    
    
    /**
     * Funzione che verifica se esiste un prodotto con lo stesso nome
     */
    func prodottoEsistente(nome: String, escludi prodottoId: UUID?) -> UUID? {
        
        let p = prodotti.filter { DataManager.comparaStringa(stringa1:  $0.nome, stringa2: nome) && $0.id != prodottoId }
        if p.isEmpty {
            return nil
        }
        return p[0].id
    }
    
    /**
     * Funzione che verifica se esiste uno scontrino  con lo stesso nome
     */
    func scontrinoEsistente(nome: String, escludi scontrinoId: UUID?) -> UUID? {
        let s = scontrini.filter { DataManager.comparaStringa(stringa1:  $0.nome, stringa2: nome) && $0.id != scontrinoId }
        if s.isEmpty {
            return nil
        }
        return s[0].id
    }
    
    /**
     * Funzione che verifica se esiste un sinonimo per questo nome
     */
    func sinonimoEsistente(nome: String) -> UUID? {
        
        let s = sinonimi.filter { DataManager.comparaStringa(stringa1:  $0.nomeVecchio, stringa2: nome)}
        if s.isEmpty {
            return nil
        }
        return s[0].id
    }
    
    
    /************************************************** 2) Funzioni di supporto per la gestione delle strutture dati  ****************************************/
    /**************************************************************************************************************************************************************/
    /**************************************************************************************************************************************************************/
    /**************************************************************************************************************************************************************/
    /*************************************************** 3) Funzioni di supporto per ricavare informazioni *************************************************/
    
    
    /**
     * Funzione che dato lo scontrino calcola l'importo totale
     */
    func calcolaTotaleScontrino(scontrino: Scontrino) -> Double {
        righeScontrini
            .filter { $0.scontrino == scontrino.id }
            .reduce(0) { $0 + $1.prezzoTotale }
    }
    
    /*********************** Funzioni di supporto per le statistiche dei prodotti ****************************/

    /**
     * Funzione che dato un Prodotto trova il numero di volte in cui è stato acquistato. è possibile specificare una selezione di scontrini,
     * se non vengono specificati allora si useranno tutti gli scontrini che contengono il prodotto
     */
    func  numeroTotaleAcquisti(prodotto: Prodotto, scontriniDaUsare: [Scontrino]? = nil) -> Int {
        
        let scontriniUtili : [Scontrino] = scontriniDaUsare != nil ? scontriniDaUsare! : scontriniConProdotto(prodotto: prodotto)
        
        return scontriniUtili.reduce(0) { totale, scontrino in
            let righe = getRigheScontrino(scontrino: scontrino, prodotto: prodotto)
            return totale + righe.reduce(0) { $0 + $1.quantita }
        }
    }
    
    
    /**
     * Funzione che dato un Prodotto trova, se presente, l'ultimo prezzo. è possibile specificare una selezione di scontrini,
     * se non vengono specificati allora si useranno tutti gli scontrini che contengono il prodotto
     */
    func ultimoPrezzoProdotto(prodotto: Prodotto, scontriniDaUsare: [Scontrino]? = nil) -> Double? {
        
        var ultimoScontrino : Scontrino
        
        if let scontrini = scontriniDaUsare {
            guard let s1 = scontrini.sorted(by: { $0.data > $1.data }).first else {
                return nil
            }
            ultimoScontrino = s1
        } else {
            guard let s2 = scontriniConProdotto(prodotto: prodotto).sorted(by: { $0.data > $1.data }).first else {
                return nil
            }
            ultimoScontrino = s2
        }
        
        let rigaScontrino = getRigheScontrino(scontrino: ultimoScontrino, prodotto: prodotto)
        return rigaScontrino.first?.prezzoSingolo
    }
    /**
     * Funzione che utilizza la funzione precedente cambiandone il risultato in una stringa
     */
    func ultimoPrezzoProdottoString (prodotto: Prodotto, scontriniDaUsare: [Scontrino]? = nil) -> String {
        
        if let value = ultimoPrezzoProdotto(prodotto: prodotto, scontriniDaUsare: scontriniDaUsare) {
            return value.formattaPrezzo()
        }
        return "N/A"
        
    }
    
    /**
     * Funzione che dato un Prodotto e una selezione di scontrini trova, se presente, l'ultimo prezzo.
     * Questa versione della funzione non riordina gli scontrini, richiedendo quindi un'array già ordinato per aumentarne la velocità
     * quando già calcolato
     */
    func ultimoPrezzoProdottoOrdinati(prodotto: Prodotto, scontriniOrdinati: [Scontrino]) -> Double? {
        
        for scontrino in scontriniOrdinati {
            let rigaScontrino = getRigheScontrino(scontrino: scontrino, prodotto: prodotto)
            if !rigaScontrino.isEmpty{
                    return rigaScontrino.first?.prezzoSingolo
            }
        }
        
        return nil
    }
    
    
    /**
     * Funzione che calcola il prezzo medio di un prodotto. è possibile specificare una selezione di scontrini,
     * se non vengono specificati allora si useranno tutti gli scontrini che contengono il prodotto
     */
    func prezzoMedioProdotto(prodotto: Prodotto, scontriniDaUsare: [Scontrino]? = nil) -> String {
        
        let scontriniUtili : [Scontrino] = scontriniDaUsare != nil ? scontriniDaUsare! : scontriniConProdotto(prodotto: prodotto)
        
        let prezzi : [Double] = scontriniUtili.flatMap { scontrino in
            getRigheScontrino(scontrino: scontrino, prodotto: prodotto).compactMap{ riga in
                riga.prezzoSingolo
            }
        }
        
        guard !prezzi.isEmpty else { return "N/A" }
        let media = prezzi.reduce(0, +) / Double(prezzi.count)
        return media.formattaPrezzo()
    }

    /**
     * Funzione che dato un Prodotto trova, se presente, il miglior prezzo. è possibile specificare una selezione di scontrini,
     * se non vengono specificati allora si useranno tutti gli scontrini che contengono il prodotto
     */
    func migliorPrezzoProdotto(prodotto: Prodotto, scontriniDaUsare: [Scontrino]? = nil) -> (Double?, Negozio?) {
        var righe = righeScontrini.filter{ $0.prodotto == prodotto.id}
        righe.sort{$0.prezzoSingolo < $1.prezzoSingolo}
        guard !righe.isEmpty else { return (nil,nil) }
        
        if let scontrini = scontriniDaUsare  {
            righe.removeAll(where: {riga in
                !scontrini.contains(where: {$0.id == riga.scontrino})
            })
            guard !righe.isEmpty else { return (nil,nil) }
            return (righe.first?.prezzoSingolo, (DataManager.getElementByUUID(arr: scontrini, id: righe.first!.scontrino) as! Scontrino).negozio)
            
        } else {
            return (righe.first?.prezzoSingolo, (DataManager.getElementByUUID(arr: scontrini, id: righe.first!.scontrino) as! Scontrino).negozio)
        }
    }
    /**
     * Funzione che utilizza la funzione precedente cambiandone il risultato in una stringa
     */
    func migliorPrezzoProdottoString(prodotto: Prodotto, scontriniDaUsare: [Scontrino]? = nil) -> String {
        
        if let value = migliorPrezzoProdotto(prodotto: prodotto, scontriniDaUsare: scontriniDaUsare).0 {
            return value.formattaPrezzo()
        }
        return "N/A"
        
    }
    
    
    
    
    
    /*********************** Funzioni di supporto per le statistiche  Spesa****************************/
    
    /**
     * Funzioni per calcolare il totale delle spese
     */
    func spesaTotaleScontrini() -> Double {
        return scontrini.reduce(0) { $0 + calcolaTotaleScontrino(scontrino: $1) }
    }
    /**
     * Funzione per calcolare la spesa media per scontrino
     */
    func spesaMediaPerScontrino() ->  Double {
        return scontrini.isEmpty ? 0 : spesaTotaleScontrini() / Double(scontrini.count)
    }
    /**
     * Funzione che calcola la spesa per negozio
     */
    func spesaPerNegozio() -> [(negozio: String, totale: Double)] {
        
        let scontriniRaggruppati = Dictionary(grouping: scontrini) { $0.negozio.rawValue }
        
        return scontriniRaggruppati.map { (negozio, scontrini) in
            let totale = scontrini.reduce(0) { $0 + calcolaTotaleScontrino(scontrino: $1) }
            return (negozio: negozio, totale: totale)
        }.sorted { $0.totale > $1.totale }
        
    }
    
    
    /**
     * Funzione che caclola le spese del prodotto settimanalmente
     */
    func getPrezziProdotto(prodotto: Prodotto, negozio: Negozio?) -> [(settimana: String, prezzo: Double)] {
        let calendar = Calendar.current
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd/MM/yy"
        
        let prezziPerScontrino = scontrini.compactMap { scontrino -> (data: Date, prezzo: Double)? in
            if negozio == nil || scontrino.negozio == negozio {
                let righeScontrino = getRigheScontrino(scontrino: scontrino, prodotto: prodotto)
                if !righeScontrino.isEmpty {
                    let prezzoMedio = righeScontrino.reduce(0) { $0 + $1.prezzoSingolo } / Double(righeScontrino.count)
                    return (data: scontrino.data, prezzo: prezzoMedio)
                }
            }
            return nil
        }
        
        let prezziRaggruppati = Dictionary(grouping: prezziPerScontrino) { elemento in
            let componenti = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: elemento.data)
            return calendar.date(from: componenti)!
        }
        
        let risultato = prezziRaggruppati.map { (inizioSettimana, prezzi) in
            let fineSettimana = calendar.date(byAdding: .day, value: 6, to: inizioSettimana)!
            let settimana = "\(dateFormatter.string(from: inizioSettimana))-\(dateFormatter.string(from: fineSettimana))"
            let prezzoMedio = prezzi.map { $0.prezzo }.reduce(0, +) / Double(prezzi.count)
            return (settimana: settimana, prezzo: prezzoMedio)
        }
        
        return risultato.sorted { $0.settimana < $1.settimana }
    }
    
    
    
    /*************************************************** 3) Funzioni di supporto per ricavare informazioni *************************************************/
    /**************************************************************************************************************************************************************/
    /**************************************************************************************************************************************************************/
    /**************************************************************************************************************************************************************/
    /********************************************************** 4) Funzioni di supporto per le interfacce  ****************************************************/
    
    /************************************************/
    /************************************************/
    /******************* 1) Prodotto ***************/
    
    /**
     *  Funzione che prende un prodotto e restituisce un array contenente gli scontrini in cui
     *  è presente il prodotto selezionato
     *
     */
    func scontriniConProdotto(prodotto: Prodotto) -> [Scontrino]{
        var res: [Scontrino] = []
        
        for rigaScontrino in righeScontrini {
            if rigaScontrino.prodotto == prodotto.id{
                if let s = DataManager.getElementByUUID(arr: scontrini, id: rigaScontrino.scontrino){
                    if !res.contains(where: {$0.id == (s as! Scontrino).id }){
                        res.append(s as! Scontrino)
                    }
                }
                
            }
        }
        res.sort {
            $0.data < $1.data
        }
        return res
    }
    
    
    /**
     * Funzione che permette di rimuovere un  prodotto
     */
    func rimuoviProdotto(_ prodotto: Prodotto) {
        
        if let index = DataManager.getIndexByUUID(arr: prodotti, id: prodotto.id){
            // Si elimina l'immagine del prodotto dal filesystem
            prodotti[index].eliminaImmagineProdotto()
            // Si rimuove il prodotto dalla lista dei prodotti
            prodotti.remove(at: index)
        }
        
        // Si rimuovono tutte le righe scontrino associate a questo prodotto
        righeScontrini.removeAll { $0.prodotto == prodotto.id }
        
        
        // Si rimuovono eventuali sinonimi associati a questo prodotto
        sinonimi.removeAll { $0.nomeNuovo == prodotto.nome }
        
        // Aggiorna gli scontrini che contenevano questo prodotto
        for scontrino in scontrini {
            if !righeScontrini.contains(where: { $0.scontrino == scontrino.id }) {
                // Se lo scontrino non ha più righe, lo rimuoviamo
                eliminaScontrino(scontrino: scontrino)
            }
        }
        
    }
    
    /**
     * Funzione che aggiorna un prodotto con un nome, una descrizione e un immagine diversa
     */
    func modificaProdotto(_ prodotto: Prodotto, nuovoNome: String, nuovaDescrizione: String, nuovaImmagine: UIImage?) {
        
        // Per non eseguire passaggi inutili li mettiamo a nil se uguali
        let nome : String? = (DataManager.rimuoviSpazi(nuovoNome) == DataManager.rimuoviSpazi(prodotto.nome)) ? nil : DataManager.rimuoviSpazi(nuovoNome)
        let descrizione : String? = ( DataManager.rimuoviSpazi(nuovaDescrizione) == DataManager.rimuoviSpazi(prodotto.descrizione)) ? nil : DataManager.rimuoviSpazi(nuovaDescrizione)
        let immagine: UIImage? = (nuovaImmagine == prodotto.getUIImage()) ? nil : nuovaImmagine
        
        
        // Modifica prodotto
        if let index = DataManager.getIndexByUUID(arr: prodotti, id: prodotto.id) {
            
            // Aggiorna funzioni
            prodotti[index].aggiorna(nome: nome, descrizione: descrizione, immagine: immagine)
            
            if let nome = nome  {
                // Aggiorna eventuali sinonimi associati
                aggiungiSinonimo(vecchio: prodotto.nome, nuovo: nome)
                
                prodotti.sort {
                    $0.nome < $1.nome
                }
            }
            
        }
        
    }
    
    /**
     * Funzione che verifica se esiste un prodotto con lo stesso nome
     */
    func unisciProdotti(prodotto1: UUID, prodotto2: UUID) {
        
        let p1 = DataManager.getElementByUUID(arr: prodotti, id: prodotto1) as! Prodotto
        let p2 = DataManager.getElementByUUID(arr: prodotti, id: prodotto2) as! Prodotto
        
        
        for i in 0..<(righeScontrini.count){
            if righeScontrini[i].prodotto == prodotto2 {
                righeScontrini[i].prodotto = prodotto1
                
            }
        }
        
        
        sinonimi.forEach{ sinonimo in
            if DataManager.comparaStringa(stringa1: sinonimo.nomeNuovo, stringa2: p2.nome){
                aggiungiSinonimo(vecchio: sinonimo.nomeVecchio, nuovo: p1.nome)
            }
        }
        sinonimi.removeAll { DataManager.comparaStringa(stringa1: $0.nomeNuovo, stringa2: p2.nome) }
        aggiungiSinonimo(vecchio: p2.nome, nuovo: p1.nome)
        
        
        if let index = DataManager.getIndexByUUID(arr: prodotti, id: prodotto2){
            // Si elimina l'immagine del prodotto dal filesystem
            prodotti[index].eliminaImmagineProdotto()
            // Si rimuove il prodotto dalla lista dei prodotti
            prodotti.remove(at: index)
        }
        
    }
    
    
    
    /************************************************/
    /************************************************/
    /*******************2)  Scontrini ***************/
    
    /**
     *  Funzione che prende uno scontrino e restituisce un array contenente i prodotti presenti
     *  nello scontrino selezionato
     *
     */
    func prodottiInScontrino(scontrino: Scontrino) -> [Prodotto]{
        var res: [Prodotto] = []
        
        for rigaScontrino in righeScontrini {
            if rigaScontrino.scontrino == scontrino.id{
                if let p  = DataManager.getElementByUUID(arr: prodotti, id: rigaScontrino.prodotto){
                    if !res.contains(where: { $0.id == (p as! Prodotto).id }){
                        res.append(p as! Prodotto)
                    }
                }
            }
            
            
        }
        res.sort {
            $0.nome < $1.nome
        }
        
        return res
    }
    
    
    
    /**
     * Funzione che dato lo scontrino in input lo elimina ed elimina i prodotti contenuti in esso
     * se non sono contenuti in altri scontrini
     */
    func eliminaScontrino(scontrino: Scontrino) {
        
        // Rimuovere lo scontrino dalla lista
        if let index = DataManager.getIndexByUUID(arr: scontrini, id: scontrino.id) {
            scontrini[index].eliminaImmagineScontrino()
            scontrini.remove(at: index)
        }
                
        // Raccogliere gli ID dei prodotti associati a questo scontrino
        let prodottiIdsNelloScontrino = righeScontrini.filter { $0.scontrino == scontrino.id }.map { $0.prodotto }
        
        // Rimuovere le righe dello scontrino
        righeScontrini.removeAll { $0.scontrino == scontrino.id }
        
        // Rimuovere i prodotti che non sono più presenti in nessun altro scontrino
        for prodottoId in prodottiIdsNelloScontrino {
            let prodottoPresenteInAltriScontrini = righeScontrini.contains { $0.prodotto == prodottoId }
            if !prodottoPresenteInAltriScontrini {
                prodotti.removeAll { $0.id == prodottoId }
            }
        }
    }
    
   
    
    /**
     * Funzione che aggiorna uno scontrino con un nome, un numeroRicevuta, un indirizzoNegozio e una data
     */
    func modificaScontrino(_ scontrino: Scontrino, nuovoNome: String, nuovaNumeroRicevuta: String, nuovoIndirizzoNegozio: String, nuovaData: Date) {
        
        // Per non eseguire passaggi inutili li mettiamo a nil se uguali
        let nome : String? = (DataManager.rimuoviSpazi(scontrino.nome) == DataManager.rimuoviSpazi(nuovoNome)) ? nil : DataManager.rimuoviSpazi(nuovoNome)
        let numeroRicevuta : String? = (DataManager.rimuoviSpazi(scontrino.numeroRicevuta) == DataManager.rimuoviSpazi(nuovaNumeroRicevuta)) ? nil : DataManager.rimuoviSpazi(nuovaNumeroRicevuta)
        let indirizzoNegozio : String? = (DataManager.rimuoviSpazi(scontrino.indirizzoNegozio) == DataManager.rimuoviSpazi(nuovoIndirizzoNegozio)) ? nil : DataManager.rimuoviSpazi(nuovoIndirizzoNegozio)
        let data : Date? = (scontrino.data == nuovaData) ? nil : nuovaData
        
         
         // Si aggiorna lo scontrino
         if let index = DataManager.getIndexByUUID(arr: scontrini, id: scontrino.id){
            scontrini[index].aggiorna(nome: nome, numeroRicevuta: numeroRicevuta, immagine: nil, negozio: nil, indirizzoNegozio: indirizzoNegozio, data: data)
         }
        
    }
    /**
     * Funzione che dati uno Scontrino, un array di Prodotto e un array di RigaScontrino,
     * si occupa di aggiornare le strutture secondo questi prodotti e queste righe.
     * Inoltre aggiunte eventuali sinonimi aggiunti
     */
    func aggiornaScontrino(scontrinoNuovo: Scontrino, prodottiNuovi: [Prodotto], righeScontrinoNuove: [RigaScontrino], sinonimiNuovi: [Sinonimo]) {
                
       
        // Si aggiornano i sinonimi
        sinonimiNuovi.forEach{s in
            aggiungiSinonimo(vecchio: s.nomeVecchio, nuovo: s.nomeNuovo)
        }
        
        // Si aggiornano i prodotti
        for prodotto in prodottiNuovi {
            if let index = DataManager.getIndexByUUID(arr: prodotti, id: prodotto.id)  {
                prodotti[index].setNome(nome: prodotto.nome)
            } else {
                prodotti.append(prodotto)
            }
        }
        // Si rimuovono i prodotti che non sono più presenti
        prodotti.removeAll(where: { prodotto in
            !prodottiNuovi.contains(where: { $0.id == prodotto.id }) &&
            !righeScontrini.contains(where: { $0.prodotto == prodotto.id && $0.scontrino != scontrinoNuovo.id })
        })
        
        // Si aggiornano le righe dello scontrino
        righeScontrini.removeAll(where: { $0.scontrino == scontrinoNuovo.id })
        righeScontrini.append(contentsOf: righeScontrinoNuove.filter { $0.quantita != 0 && $0.prezzoSingolo != 0 })
        
    }
    
    
    
    /******************************************************************/
    /******************************************************************/
    /*******************3)  ModificaScontrinoVIEW***************/
    
    
    /**
     * Funzione che si restituisce le righeScontrino che contengono quel determinato prodotto.
     * Utilizzata nel caso lo scontrino non sia stato ancora confermato e per questo righeScontrini è un array relativo a un solo scontrino.
     *
     */
    static func getRigheScontrino(prodotto p: Prodotto, righeScontrini rS: [RigaScontrino]) -> [RigaScontrino]{
        var res :[RigaScontrino] = []
        
        for r in rS{
            if r.prodotto == p.id  {
                res.append(r)
            }
        }
        return res
        
    }
    
    
    
    /**
     * Funzione che dati i prodottiNuovi e date le righeScontrinoNuove rimuove i prodotti che sono stati eliminati
     */
    static func rimuoviArticolo(prodottiNuovi: Binding<[Prodotto]>, righeScontrinoNuove: Binding<[RigaScontrino]>, rigaScontrino: RigaScontrino) {
        
        
        righeScontrinoNuove.wrappedValue.removeAll { $0.id == rigaScontrino.id }
        
        if !righeScontrinoNuove.wrappedValue.contains(where: {$0.prodotto == rigaScontrino.prodotto}){
            prodottiNuovi.wrappedValue.removeAll(where: {$0.id == rigaScontrino.prodotto})
        }
        
    }
    
    
    /**
     * Funzione che dato un prodotto e una stringa cambia il nome del prodotto con la stringa e
     * salvando la corrispondenza in sinonimi
     *
     */
    static func cambiaNome(prodotto p: Binding<Prodotto>, nuovoNome: String, sinonimiNuovi: Binding<[Sinonimo]>) {
        
        // Aggiungo sinonimo a array temporaneo perciò non viene utilizzato aggiungiSinonim0
        let vecchio = DataManager.rimuoviSpazi(p.wrappedValue.nome)
        let nuovo = DataManager.rimuoviSpazi(nuovoNome)
        
        if vecchio == nuovo {
            return
        }
        var aggiungere = true
        
        for i in 0..<(sinonimiNuovi.wrappedValue.count) {
            
            if DataManager.comparaStringa(stringa1: sinonimiNuovi[i].wrappedValue.nomeVecchio, stringa2: vecchio){
                sinonimiNuovi[i].wrappedValue.setNomeNuovo(nomeNuovo: nuovo)
                aggiungere = false
            }
            
            if DataManager.comparaStringa(stringa1: sinonimiNuovi[i].wrappedValue.nomeVecchio, stringa2: nuovo){
                if !DataManager.comparaStringa(stringa1: sinonimiNuovi[i].wrappedValue.nomeNuovo, stringa2: vecchio) {
                    sinonimiNuovi.wrappedValue.append(Sinonimo(nomeVecchio: vecchio, nomeNuovo: sinonimiNuovi[i].wrappedValue.nomeNuovo))
                    aggiungere = false
                }
            }
            
            
            if DataManager.comparaStringa(stringa1: sinonimiNuovi[i].wrappedValue.nomeNuovo, stringa2: vecchio) {
                if !DataManager.comparaStringa(stringa1: sinonimiNuovi[i].wrappedValue.nomeVecchio, stringa2: nuovo){
                    sinonimiNuovi[i].wrappedValue.setNomeNuovo(nomeNuovo: nuovo)
                    aggiungere = false // Solo in questo caso non salviamo tutte le corrispondenze ma solo primo --> ultimo
                } else{
                    sinonimiNuovi.wrappedValue.remove(at: i)
                }
            }
        }
        
        if aggiungere {
            sinonimiNuovi.wrappedValue.append(Sinonimo(nomeVecchio: vecchio, nomeNuovo: nuovo))
        }
        
        
        // Modifico nome
        p.wrappedValue.nome = nuovo
        
    }
    
    
    
    /************************************************** 4) Funzioni di supporto per le interfacce  ****************************************/
    /******************************************************************************************************************************************/
    /******************************************************************************************************************************************/
    /******************************************************************************************************************************************/
    /************************************************** 5) Funzioni di supporto per la scansione  ****************************************/
    
    /**
     * Funzione che si occupa di aggiungere i nuovi prodotti alle strutture dati temporanee
     * passate come parametri
     *
     */
    func  creazioneNuovoScontrino(scontrino: Binding<Scontrino?>, nuoviProdotti: Binding<[Prodotto]>, nuoveRigheScontrini: Binding<[RigaScontrino]>, prodottiRiconosciuti: [ScansionaManager.ProdottoRiconosciuto]){


        
        if let s = scontrino.wrappedValue {
            
            scontrino.wrappedValue?.setNome(nome: generaNomeScontrinoValido())

            
            for nP in prodottiRiconosciuti {
                
                // Creare il prodotto
                var nuovoProdotto: Prodotto
                
                
                // Se c'è un sinonimo cambiamo già il nome
                if let n = getSinonimoProdotto(nome: nP.nome){
                    nuovoProdotto = Prodotto(nome:  DataManager.rimuoviSpazi(n))
                } else {
                    nuovoProdotto = Prodotto(nome: DataManager.rimuoviSpazi(nP.nome))
                }
                
                // Controllare se esiste un prodotto con quel nome
                for p in prodotti {
                    if DataManager.comparaStringa(stringa1: p.nome, stringa2: nuovoProdotto.nome){
                        nuovoProdotto = p // Se esiste prenderlo, per non cambiare l'UUID
                    }
                }
                // Controllo anche se c'è nello stesso scontrino
                for p in nuoviProdotti.wrappedValue {
                    if DataManager.comparaStringa(stringa1: p.nome, stringa2: nuovoProdotto.nome) {
                        nuovoProdotto = p // Se esiste prenderlo, per non cambiare l'UUID
                    }
                }
                
                // Aggiunge il prodotto e la riga scontrino
                if !nuoviProdotti.wrappedValue.contains(where: {$0.id == nuovoProdotto.id}){
                    nuoviProdotti.wrappedValue.append(nuovoProdotto)
                }
                nuoveRigheScontrini.wrappedValue.append(RigaScontrino(prodotto: nuovoProdotto.id, scontrino: s.id, quantita: nP.quantita, prezzoSingolo: nP.prezzo))
            }
        }
        
    }
    
    
    
    /**
     * Funzione che si occupa di aggiungere i nuovi prodotti alle strutture dati temporanee
     * passate come parametri
     *
     */
    func caricaNuoviDati(scontrino: Scontrino, nuoviProdotti nP: [Prodotto], nuoveRigheScontrini nRS: [RigaScontrino], sinonimiNuovi: [Sinonimo]){
        
        // Si rimuovono le righe con quantita 0 o prezzo 0
        var nuoveRigheScontrini = nRS
        nuoveRigheScontrini.removeAll(where: {$0.quantita == 0 || $0.prezzoSingolo == 0})
        
        var nuoviProdotti = nP
        for prodotto in nuoviProdotti {
            // Si verifica se il prodotto è ancora presente tra le righe dello scontrino
            if !nuoveRigheScontrini.contains(where: { $0.prodotto == prodotto.id }) {
                // Se il prodotto non è più presente, si rimuove
                nuoviProdotti.removeAll(where:{ $0.id == prodotto.id })
            }
        }
        
        scontrini.append(scontrino)
        scontrini.sort{
            $0.nome < $1.nome
        }
        
        
        sinonimiNuovi.forEach{s in
            aggiungiSinonimo(vecchio: s.nomeVecchio, nuovo: s.nomeNuovo)
        }
        
        
        
        nuoviProdotti.forEach{p in
            if !prodotti.contains(where: { $0.id == p.id }){
                prodotti.append(p)
            } else {
                // Se è stato sostituito con un sinonimo bisogna cambiare il nome anche nell'array principale
                for i in 0..<(prodotti.count){
                    if prodotti[i].id == p.id{
                        prodotti[i].setNome(nome: p.nome)
                    }
                }
            }
        }
        prodotti.sort {
            $0.nome < $1.nome
        }
        
        nuoveRigheScontrini.forEach{ rS in
            if !righeScontrini.contains(where: { $0.id == rS.id }){
                righeScontrini.append(rS)
            }
        }
        
    }
    
    /**
     * Funzione che si occupa di eliminare i dati temporanei  sui nuovi prodotti
     *
     */
    static func cancellaDati(immagineScontrino: Binding<UIImage?>, scontrinoNuovo:Binding<Scontrino?>, prodottiNuovi:Binding<[Prodotto]>, righeScontrinoNuove: Binding<[RigaScontrino]>, prodottiRilevati: Binding<[ScansionaManager.ProdottoRiconosciuto]>, sinonimiNuovi: Binding<[Sinonimo]>) {
        immagineScontrino.wrappedValue = nil
        scontrinoNuovo.wrappedValue = nil
        prodottiNuovi.wrappedValue = []
        righeScontrinoNuove.wrappedValue = []
        prodottiRilevati.wrappedValue = []
        sinonimiNuovi.wrappedValue = []
    }
    
    
    
    
    
    
    /************************************************* 5) Funzioni di supporto per la scansione   *************************************/
    /****************************************************************************************************************************************/
    /****************************************************************************************************************************************/
    /****************************************************************************************************************************************/
    /****************************************************************************************************************************************/
    /****************************************************************************************************************************************/
    /****************************************************************************************************************************************/
    
}


/*
 * Struct di supporto che rappresenta messaggi di errore
 */
struct MessaggioErrore: Identifiable {
    let id = UUID()
    let message: String
}

