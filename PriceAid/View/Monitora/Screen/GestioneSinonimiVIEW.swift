import SwiftUI

struct GestioneSinonimiVIEW: View {
    @Environment(DataManager.self) private var dataManager: DataManager
    
    
    // Stati per capire come filtrare i sinonimi
    @State private var testoRicerca = ""
    
    @State private var nuovoSinonimo: (vecchio: String, nuovo: String) = ("", "")
    @State private var sinonimoDaModificare: Sinonimo?
    
    
    // Stati per mostrare gli alert
    @State private var mostraAlert = false
    @State private var messaggioAlert = ""


    private var sinonimiFiltrati: [Sinonimo] {
        var sinonimiF = dataManager.sinonimi
        if !testoRicerca.isEmpty {
            sinonimiF = sinonimiF.filter {
                $0.nomeVecchio.lowercased().contains(testoRicerca.lowercased()) ||
                $0.nomeNuovo.lowercased().contains(testoRicerca.lowercased())
            }
        }
        return sinonimiF
    }
    
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                barraRicerca
                
                
                List {
                    Group {
                        aggiuntaSinonimo
                        if !dataManager.sinonimi.isEmpty{
                            elencoSinonimi
                        }
                    }
                    .listRowBackground(Color.colore1)
                }
                .scrollContentBackground(.hidden)
                
                .listStyle(InsetGroupedListStyle())
                
            }
            .navigationTitle("Gestione Sinonimi")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack{
                        Text("Gestione Sinonimi")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.colore2)
                    }
                }
            }
            .background(Color.colore2)
            .alert("Attenzione!", isPresented: $mostraAlert) {
                Button("OK", role: .cancel) {}
            } message:{ Text(messaggioAlert) }

        }
        
    }
    
    
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /************************************************** View di supporto ****************************************/
    
    private var barraRicerca: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            TextField("Cerca sinonimi", text: $testoRicerca)
                .textFieldStyle(RoundedBorderTextFieldStyle())
        }
        .padding()
        .background(Color.colore1)
    }
    
    private var aggiuntaSinonimo: some View {
        Section(header: Text("Aggiungi nuovo sinonimo").foregroundColor(.colore4).fontWeight(.bold)) {
            HStack {
                TextField("Nome vecchio", text: $nuovoSinonimo.vecchio)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                Image(systemName: "arrow.right")
                    .foregroundColor(.colore4)
                
                TextField("Nome nuovo", text: $nuovoSinonimo.nuovo)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                Button(action: aggiungiSinonimo) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.colore4)
                        .font(.title2)
                }
            }
            .padding(.vertical, 8)
        }
    }
    
    private var elencoSinonimi: some View {
        Section(header: Text("Sinonimi esistenti").foregroundColor(.colore4).fontWeight(.bold)) {
            ForEach(sinonimiFiltrati) { sinonimo in
                
                if sinonimoDaModificare?.id == sinonimo.id {
                    HStack {
                        Button(action: {sinonimoDaModificare = nil }) {
                            Image(systemName: "x.circle.fill")
                                .foregroundColor(.colore5)
                        }
                        
                        TextField("Nome vecchio", text: Binding(
                            get: { sinonimoDaModificare?.nomeVecchio ?? "" },
                            set: { sinonimoDaModificare?.setNomeVecchio(nomeVecchio: $0) }
                        ))
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        
                        Image(systemName: "arrow.right")
                            .foregroundColor(.colore4)
                        
                        TextField("Nome nuovo", text: Binding(
                            get: { sinonimoDaModificare?.nomeNuovo ?? "" },
                            set: { sinonimoDaModificare?.setNomeNuovo(nomeNuovo: $0) }
                        ))
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        
                        Button(action: salvaModifiche) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.colore3)
                        }
                    }
                } else {
                    HStack {
                        Spacer()
                        Text(sinonimo.nomeVecchio)
                            .foregroundColor(.colore2)
                        Spacer()
                        Image(systemName: "arrow.right")
                            .foregroundColor(.colore4)
                        Spacer()
                        Text(sinonimo.nomeNuovo)
                            .foregroundColor(.colore2)
                        Spacer()
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            eliminaSinonimo(sinonimo)
                        } label: {
                            Label("Elimina", systemImage: "trash")
                        }
                        .tint(.colore5)
                    }
                    .swipeActions(edge: .leading) {
                        Button {
                            sinonimoDaModificare = sinonimo
                        } label: {
                            Label("Modifica", systemImage: "pencil")
                        }
                        .tint(.colore4)
                    }
                    
                }
            }
            
        }
    }
    
    
    

    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /********************************************** Funzioni di supporto ****************************************/
    
    private func aggiungiSinonimo() {
        guard !nuovoSinonimo.vecchio.isEmpty && !nuovoSinonimo.nuovo.isEmpty else {
            messaggioAlert = "Entrambi i campi devono essere compilati."
            mostraAlert = true
            return
        }

        if DataManager.comparaStringa(stringa1: nuovoSinonimo.vecchio, stringa2: nuovoSinonimo.nuovo ) {
            messaggioAlert = "Il nome vecchio e nuovo non possono essere uguali."
            mostraAlert = true
            return
        }

        dataManager.aggiungiSinonimo(vecchio: DataManager.rimuoviSpazi(nuovoSinonimo.vecchio), nuovo: DataManager.rimuoviSpazi(nuovoSinonimo.nuovo))
        nuovoSinonimo = ("", "")
    }

    private func eliminaSinonimo(_ sinonimo: Sinonimo) {
        if let index = DataManager.getIndexByUUID(arr: dataManager.sinonimi, id: sinonimo.id) {
            dataManager.sinonimi.remove(at: index)
        }
    }
    
    private func salvaModifiche() {
        guard let sinonimo = sinonimoDaModificare else { return }
        
        if sinonimo.nomeVecchio.isEmpty || sinonimo.nomeNuovo.isEmpty {
            messaggioAlert = "Entrambi i campi devono essere compilati."
            mostraAlert = true
            return
        }
        
        if DataManager.comparaStringa(stringa1: sinonimo.nomeVecchio, stringa2: sinonimo.nomeNuovo){
            messaggioAlert = "Il nome vecchio e nuovo non possono essere uguali."
            mostraAlert = true
            return
        }
        
        if let index = dataManager.sinonimi.firstIndex(where: { $0.id == sinonimo.id }) {
            dataManager.sinonimi[index] = sinonimo
        }
        
        sinonimoDaModificare = nil
    }
}


