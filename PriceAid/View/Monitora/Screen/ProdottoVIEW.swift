import SwiftUI

struct ProdottoVIEW: View {
    
    @Environment(DataManager.self) private var dataManager: DataManager
    @Binding var prodotto: Prodotto
    
    // Stati per mostare sheet/alert
    @State private var isModificaDettagli = false
    @State private var isImmagineFullScreen = false
    @State private var mostraAlertConferma = false
    
    @Environment(\.presentationMode) var presentationMode
    
    private var scontriniProdotto: [Scontrino] {
        dataManager.scontriniConProdotto(prodotto: prodotto)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    immagineProdotto
                    dettagliProdotto
                    listaScontrini
                }
                .padding()
            }
            .background( .colore2)
            .scrollIndicators(.hidden)
            .toolbarBackground(.colore1, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .navigationTitle(prodotto.nome)
            
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack{
                        Text(prodotto.nome)
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundStyle(.colore2)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    menuModifica
                }
            }
            .sheet(isPresented: $isModificaDettagli) {
                ModificaProdottoVIEW(prodotto: $prodotto)
                    .onDisappear{
                        if !dataManager.prodotti.contains(where: {$0.id == prodotto.id}){
                            presentationMode.wrappedValue.dismiss()
                        }}
            }
            .fullScreenCover(isPresented: $isImmagineFullScreen) {
                ImmagineFullScreenVIEW(immagine: prodotto.getUIImage(), isImmagineFullScreen: $isImmagineFullScreen)
            }
            .alert("Attenzione!", isPresented: $mostraAlertConferma) {
                Button("Elimina", role: .destructive) {eliminaProdotto()}
                Button("Cancella", role: .cancel) {}
            } message:{ Text("Sei sicuro di voler eliminare questo prodotto?")}
            
        }
    }
    
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /************************************************** View di supporto ****************************************/
    
    private var immagineProdotto: some View {
        prodotto.mostraImmagine()
            .resizable()
            .scaledToFit()
            .frame(height: 230)
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .shadow(radius: 15)
            .onTapGesture {
                isImmagineFullScreen = true
            }
            .padding(.vertical, 10)
    }
    
    private var dettagliProdotto: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(prodotto.nome)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(.colore1)
            
            Text(prodotto.descrizione)
                .font(.body)
                .foregroundStyle(.colore1)
            
            HStack{
                Spacer()
                NavigationLink(destination: StatisticheProdottoVIEW(prodotto: $prodotto)) {
                    HStack {
                        Text("Visualizza statistiche")
                    }
                        .padding()
                        .background(.colore4)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                }
                Spacer()
            }
        }
        .padding(.vertical, 10)
    }
    
    
    
    private var listaScontrini: some View {
        VStack(alignment: .leading) {
            Text("Scontrini contenenti questo prodotto")
                .font(.title3)
                .fontWeight(.semibold)
                .padding(.leading, 10)
                .foregroundStyle(.colore1)
            
            ForEach(scontriniProdotto, id: \.id) { scontrino in
                NavigationLink(destination: ScontrinoVIEW(scontrino: .constant(scontrino))) {
                    singoloScontrino(scontrino: scontrino)
                }
            }
            
        }
        .padding(.vertical, 20)
    }
    
    
    
    private var menuModifica: some View {
        Menu {
            Button(action: { isModificaDettagli = true }) {
                Label("Modifica", systemImage: "pencil")
            }
            Button(action: { mostraAlertConferma = true }) {
                Label("Elimina", systemImage: "trash")
            }
        } label: {
            Image(systemName: "ellipsis.circle")
        }
    }
        
    
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /************************************************** Funzioni di supporto ****************************************/
    
    private func eliminaProdotto() {
        dataManager.rimuoviProdotto(prodotto)
        presentationMode.wrappedValue.dismiss()
    }
}


/****************************************************************************************************************/
/****************************************************************************************************************/
/****************************************************************************************************************/
/************************************************** Struct di supporto ****************************************/

struct singoloScontrino: View {
    let scontrino: Scontrino
    
    var body: some View {
        HStack {
            scontrino.mostraImmagine()
                .resizable()
                .scaledToFit()
                .frame(width: 60, height: 60)
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.colore4, lineWidth: 1)
                )
            
            VStack(alignment: .leading) {
                Text(scontrino.nome)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(.colore1)
                Text(scontrino.data.formatted(date: .abbreviated, time: .shortened))
                    .font(.subheadline)
                    .foregroundStyle(.colore4)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundStyle(.colore4)
        }
        .padding()
        .background(Color.white.opacity(0.5))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.colore1, lineWidth: 1)
        )
        
    }
}

