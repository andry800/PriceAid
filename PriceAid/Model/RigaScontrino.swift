import Foundation

struct RigaScontrino: Identifiable, Codable{
    
    var id = UUID()
    var prodotto: UUID
    var scontrino: UUID
    var quantita: Int
    var prezzoSingolo: Double
    
    var prezzoTotale: Double {
        return prezzoSingolo * Double(quantita)
    }
 
    init(prodotto: UUID, scontrino: UUID, prezzoSingolo: Double) {
        self.prodotto = prodotto
        self.scontrino = scontrino
        self.quantita = 1
        self.prezzoSingolo = prezzoSingolo
    }
    init(prodotto: UUID, scontrino: UUID, quantita: Int, prezzoSingolo: Double) {
        self.prodotto = prodotto
        self.scontrino = scontrino
        self.quantita = quantita
        self.prezzoSingolo = prezzoSingolo
    }
    
    
    /**
     * Funzioni set per gestire correttamente l'aggiornamento delle variabili
     */

    mutating func setProdotto(prodotto: UUID){
        self.prodotto = prodotto
    }
    mutating func setScontrino(scontrino: UUID){
        self.scontrino = scontrino
    }
    mutating func setQuantita(quantita: Int){
        self.quantita = quantita
    }
    mutating func setPrezzoSingolo(prezzoSingolo: Double){
        self.prezzoSingolo = prezzoSingolo
    }
    
}
