import Foundation

struct Sinonimo: Identifiable, Codable{
    
    var id = UUID()
    var nomeVecchio: String
    var nomeNuovo: String
    
    init(nomeVecchio: String, nomeNuovo: String) {
        self.nomeVecchio = nomeVecchio
        self.nomeNuovo = nomeNuovo
    }
    
    /**
     * Funzioni set per gestire correttamente l'aggiornamento delle variabili
     */
    mutating func setNomeVecchio(nomeVecchio: String){
        self.nomeVecchio = nomeVecchio
    }
    mutating func setNomeNuovo(nomeNuovo: String){
        self.nomeNuovo = nomeNuovo
    }
    

}
