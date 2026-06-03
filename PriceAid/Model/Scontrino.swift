import Foundation
import SwiftUI


struct Scontrino: Identifiable, Codable {
    
    var id = UUID()
    var nome: String
    var numeroRicevuta: String
    var nomeFileImmagine: String?
    var negozio: Negozio
    var indirizzoNegozio: String
    var data: Date
    
    private var percorsoImmagine: URL? {
        do{
            let dir = try FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            var d = dir.appendingPathComponent("Img").appendingPathComponent("Scontrini")
            
            if !FileManager.default.fileExists(atPath: d.path) {
                Scontrino.creaDirectory()
            }

            if let nomePercorso = self.nomeFileImmagine{
                d = d.appendingPathComponent(nomePercorso)
                return d
            }
            
            return nil
        }
        catch {
            print("Errore nella ricerca path dell'immagine scontrino: \(error)")

            return nil
        }
    }
    
    /**
     * Funzioni che permette di creare la cartella dove verranno inserite le immagini degli scontrini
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
            
            dataPath = dataPath.appendingPathComponent("Scontrini")
            if !FileManager.default.fileExists(atPath: dataPath.path) {
                try FileManager.default.createDirectory(atPath: dataPath.path, withIntermediateDirectories: true, attributes: nil)
            }
            
        } catch {
            print("Errore nella creazione della cartella per salvare immagini scontrino: \(error)")
            
        }
        
    }
    
    
    
    init(nome: String, numeroRicevuta: String, immagine: UIImage, negozio: Negozio, indirizzoNegozio: String, data: Date) {
        self.nome = nome
        self.numeroRicevuta = numeroRicevuta
        self.negozio = negozio
        self.indirizzoNegozio = indirizzoNegozio
        self.data = data
        self.nomeFileImmagine = "\(self.nome).png"
        
        salvaImmagine(immagine)
    }
    
    
       
    func salvaImmagine(_ immagine: UIImage) {
        guard let percorso = percorsoImmagine else { return }
        do {
            if let data = immagine.pngData() {
                try data.write(to: percorso)
            }
        } catch {
            print("Errore nel salvataggio dell'immagine dello scontrino: \(error)")
        }
    }
    
    
    
    
    
    
    /**
     * Funzioni set per gestire correttamente l'aggiornamento delle variabili
     */
    
    mutating func setNome(nome: String) {
        self.nome = nome
        rinominaFileImmagine()
    }
    
    mutating func setNumeroRicevuta(numeroRicevuta: String) {
        self.numeroRicevuta = numeroRicevuta
    }
    
    mutating func setImmagine(immagine: UIImage) {
        eliminaImmagineScontrino()
        self.nomeFileImmagine = "\(self.nome).png"
        salvaImmagine(immagine)
    }
    
    mutating func setNegozio(negozio: Negozio) {
        self.negozio = negozio
    }
    
    mutating func setIndirizzoNegozio(indirizzoNegozio: String) {
        self.indirizzoNegozio = indirizzoNegozio
    }
    
    mutating func setData(data: Date) {
        self.data = data
    }
    /**
     * Funzione che permette di aggiornare tutti gli attributi contemporaneamente.
     * Accettando optional, può gestire anche i casi parziali
     */
    mutating func aggiorna(nome: String?, numeroRicevuta: String?, immagine: UIImage?, negozio: Negozio?, indirizzoNegozio: String?, data: Date?) {
        if let nome = nome {
            setNome(nome: nome)
        }
        if let numeroRicevuta = numeroRicevuta {
            setNumeroRicevuta(numeroRicevuta: numeroRicevuta)
        }
        if let immagine = immagine {
            setImmagine(immagine: immagine)
        }
        if let negozio = negozio {
            setNegozio(negozio: negozio)
        }
        if let indirizzoNegozio = indirizzoNegozio {
            setIndirizzoNegozio(indirizzoNegozio: indirizzoNegozio)
        }
        if let data = data {
            setData(data: data)
        }
    }
    /**
     * Funzione che restituisce l'immagine del prodotto
     */
    func getUIImage() -> UIImage {
        guard let percorso = percorsoImmagine,
              let immagine = UIImage(contentsOfFile: percorso.path) else {
            return UIImage(named: "errore_immagine") ?? UIImage()
        }
        return immagine
    }
    func mostraImmagine() -> Image {
        return Image(uiImage: getUIImage())
    }
    
    
    /**
     * Funzione che elimina l'immagine dello scontrino
     */
    mutating func eliminaImmagineScontrino() {
        guard let percorso = percorsoImmagine else { return }
        do {
            try FileManager.default.removeItem(at: percorso)
            nomeFileImmagine = nil
        } catch {
            print("Errore nell'eliminazione dell'immagine dello scontrino: \(error)")
        }
    }
    


    /**
     * Funzione che sposta l'immagine dello scontrino quando cambia nome
     */
    mutating func rinominaFileImmagine() {
        
        guard let vecchioPercorso = percorsoImmagine else { return }
        let vecchioNome = self.nomeFileImmagine
        let nuovoNome = "\(self.nome).png"

        guard nuovoNome != vecchioNome else { return }
        
        self.nomeFileImmagine = "\(self.nome).png"
        guard let nuovoPercorso = percorsoImmagine else {
            self.nomeFileImmagine = vecchioNome
            return
        }
        do {
            if FileManager.default.fileExists(atPath: nuovoPercorso.path) {
                try FileManager.default.removeItem(at: nuovoPercorso)
            }
            try FileManager.default.moveItem(at: vecchioPercorso, to: nuovoPercorso)
        } catch {
            self.nomeFileImmagine = vecchioNome
            print("Errore nel rinominare il file dell'immagine dello scontrino: \(error)")
        }
    }
    
  
}

