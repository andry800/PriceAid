import Foundation
import SwiftUI

struct Prodotto: Identifiable, Codable, Hashable {
    
    var id = UUID()
    var nome: String
    var descrizione: String
    var immagine: String
    
    
    // Ottenere la cartella contenente le immagini dei prodotti dell'App
    var documentsDirectory: URL? {
        do{
            let dir = try FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            var d = dir.appendingPathComponent("Img").appendingPathComponent("Prodotti")
                
            if !FileManager.default.fileExists(atPath: d.path) {
                Prodotto.creaDirectory()
            }
            
            d = d.appendingPathComponent(self.immagine)
            return d
       
        }
        catch {
            return nil
        }

    }
    
    /**
     * Funzioni che permette di creare la directory dove verranno salvate le immagini dei prodotti
     */
    static func creaDirectory(){
        let paths = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)
        let documentsDirectory = paths[0]
        let docURL = URL(string: documentsDirectory)!
        var dataPath = docURL.appendingPathComponent("Img")
        
        do {
            if !FileManager.default.fileExists(atPath: dataPath.path) {
                try FileManager.default.createDirectory(atPath: dataPath.path, withIntermediateDirectories: true, attributes: nil)
            }
            
            dataPath = dataPath.appendingPathComponent("Prodotti")
            if !FileManager.default.fileExists(atPath: dataPath.path) {
                try FileManager.default.createDirectory(atPath: dataPath.path, withIntermediateDirectories: true, attributes: nil)
            }
            
        } catch {
            print("Errore nella creazione della cartella per le immagini dei prodotti: \(error)")
        }
        
    }
    

    
    init(nome: String, descrizione: String = "Inserisci descrizione ...") {
        self.nome = nome
        self.descrizione = descrizione
        self.immagine = "immagine_mancante"
    }
    
    init(nome: String, descrizione: String = "Inserisci descrizione ...", immagine: UIImage) {
        self.nome = nome
        self.descrizione = descrizione
        self.immagine = nome + ".png"
        
        // Creazione URL per l'immagine
        guard let url = self.documentsDirectory else {
            return
        }
        
        // Inserimento immagine
        if let data = immagine.pngData() {
            do {
                try data.write(to: url)
            } catch {
                print("Errore nel salvataggio del file dell'immagine del prodotto: \(error)")
            }
        }
        
    }
    
    
    /**
     * Funzioni set per gestire correttamente l'aggiornamento delle variabili
     */
    mutating func setNome(nome: String){
        self.nome = nome
        
        // Cambiare nome all'immagine salvata se presente
        if immagine != "immagine_mancante" {
            setImmagine(immagine: getUIImage())
        }
        
    }
    mutating func setDescrizione(descrizione: String){
        self.descrizione = descrizione
    }
    mutating func setImmagine(immagine: UIImage){
        
        // Elimino l'immagine perchè se è cambiato il nome rimarrebbe
        eliminaImmagineProdotto()
        
        if immagine == UIImage(named: "immagine_mancante"){
            self.immagine = "immagine_mancante" // Tentativo di salvare l'immagine di default
            return
        }
        

        self.immagine = nome + ".png"
    
        // Creazione URL per l'immagine
        guard let url = self.documentsDirectory else {
            self.immagine = "immagine_mancante" // Errore nel salvataggio
            return
        }
        

        // Inserimento immagine
        if let data = immagine.pngData() {
            do {
                try data.write(to: url)
            } catch {
                self.immagine = "immagine_mancante" // Errore nel salvataggio
                print("Errore nel modificare il file dell'immagine del prodotto: \(error)")

            }
        }
        
        
    }
    /**
     * Funzione che permette di aggiornare tutti gli attributi contemporaneamente.
     * Accettando optional, può gestire anche i casi parziali
     */
    mutating func aggiorna(nome: String?, descrizione: String?, immagine: UIImage?){
        
        if let descrizione = descrizione {
            setDescrizione(descrizione: descrizione)
        }

        if let nome = nome {
            self.nome = nome
            
            // Cambiare nome all'immagine
            if let imm = immagine {
                // Cambia direttamente con la nuova immagine se aggiunta
                setImmagine(immagine: imm)
            } else if self.immagine != "immagine_mancante" {
                // Cambia nome alla vecchia se presente
                setImmagine(immagine: getUIImage())
            }
            
        } else if let immagine = immagine {
            setImmagine(immagine: immagine)
        }
       
    }
    
    
    
    
    /**
     * Funzione che restituisce l'immagine del prodotto
     */
    func getUIImage() -> UIImage {
        // Immagine non inserita
        if  immagine == "immagine_mancante" {
            return UIImage(named: "immagine_mancante")!
        }
        // Immagine inserita
        // Creazione URL per l'immagine
        guard let url = documentsDirectory else {
            return UIImage(named: "errore_immagine")!
        }
        // Prelevare immagine, se non presente mostra un'immagine di default
        if let immagineMostrata = UIImage(contentsOfFile: url.path) {
            return immagineMostrata
        } else {
            return UIImage(named: "errore_immagine")!
        }
    }
    func mostraImmagine() -> Image {
        return Image(uiImage: getUIImage())
    }
    
    
    /**
     * Funzione che elimina l'immagine del prodotto
     */
    mutating func eliminaImmagineProdotto() {
        
        // Immagine non inserita
        if immagine == "immagine_mancante" {
            return
        }
        
        guard let url = self.documentsDirectory else {
            immagine = "immagine_mancante" // Immagine non trovata
            return
        }
        
        do {
            try FileManager.default.removeItem(at: url)
        } catch {
            // Immagine non trovata
            print("Errore nell'eliminazione dell'immagine del prodotto: \(error)")

        }
        
        immagine = "immagine_mancante"
    }
       

}


