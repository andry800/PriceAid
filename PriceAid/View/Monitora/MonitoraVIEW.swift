import SwiftUI


struct MonitoraVIEW: View {
    
    @Environment(DataManager.self) private var dataManager: DataManager

    var body: some View {
        NavigationStack {
            ScrollView{
                VStack(spacing: 20) {
                    
                    sezioneProdotti
                    sezioneScontrini
                    
                    
                    NavigationLink(destination: GestioneSinonimiVIEW()) {
                                            Text("Gestione Sinonimi")
                                                .font(.headline)
                                                .padding()
                                                .background(Color.colore4)
                                                .foregroundColor(.white)
                                                .cornerRadius(10)
                                        }
                                        
                                        Spacer()
                    
                    Spacer()
                    
                }
                .padding(.top, 25)

            }
            .padding([.horizontal, .bottom],20)
            .toolbarBackground(.colore1, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .navigationTitle("Monitora")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack{
                        Text("Monitora")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundStyle(.colore2)
                    }
                }
                ToolbarItem(placement: .topBarTrailing){
                    Button("Reset") {
                        dataManager.pulisciData()
                    }
                    .padding(.trailing, 8)
                    .padding(2)
                    .background(.colore4)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    
                }
            }
            .background( .colore2)
            .scrollIndicators(.hidden)
        }
    
    }
    
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /************************************************** View di supporto ****************************************/
    
    
    
    private var sezioneProdotti: some View {
        Section{
            VStack{
               sezioneHeader(title: "Prodotti", destination: ListaProdottiVIEW())
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 15) {
                        ForEach(dataManager.prodotti.prefix(10),   id: \.id) { prodotto in
                            NavigationLink(destination: ProdottoVIEW(prodotto: .constant(prodotto))) {
                                SingoloProdotto(prodotto: prodotto)
                            }
                        }
                    }
                }
                
                
                Spacer()
            }
        }
        .frame(height: dataManager.scontrini.isEmpty ? 110 : 180)
        .padding()
        .background(.colore1)
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.colore1, lineWidth: 1)
        )

        

    }
                
           
         
        
    private var sezioneScontrini: some View {
        Section{
            VStack{
                sezioneHeader(title: "Scontrini", destination: ListaScontriniVIEW())
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 15) {
                        ForEach(dataManager.scontrini.prefix(10)) { scontrino in
                            NavigationLink(destination: ScontrinoVIEW(scontrino: .constant(scontrino))) {
                                SingoloScontrino(scontrino: scontrino)
                            }
                        }
                    }
                }
                Spacer()
            }
        }
        .frame(height: dataManager.scontrini.isEmpty ? 110 : 180)
        .padding()
        .background(.colore1)
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.colore1, lineWidth: 1)
        )
        
    }
    
    
    private func sezioneHeader<Destination:  View> (title: String, destination:  Destination) -> some View {
        HStack {
            Text(title)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(Color.colore4)
                .padding(.leading, 15)
            Spacer()
            NavigationLink(destination: destination) {
                Text("Vedi Tutto")
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.colore4)
            }
        }
    }

    
   
    
}


/****************************************************************************************************************/
/****************************************************************************************************************/
/****************************************************************************************************************/
/************************************************** Struct di supporto ****************************************/


struct SingoloProdotto: View {
    
    let prodotto: Prodotto
    
    var body: some View {
        VStack {
            
            prodotto.mostraImmagine()
                .resizable()
                .scaledToFill()
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 15))
                
            
            Text(prodotto.nome)
                .font(.caption)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.colore2)
            Spacer()
        }
        .frame(width:100, height: 125)
        .padding([.horizontal, .bottom],5)
        .padding(.top, 10)
        .cornerRadius(15)
        .overlay(
            RoundedRectangle(cornerRadius: 15)
            .stroke(Color.colore4, lineWidth: 1)
                   )
        .shadow(color: Color.colore2.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

struct SingoloScontrino: View {
    
    @Environment(DataManager.self) private var dataManager: DataManager

    let scontrino: Scontrino
    
    var body: some View {
        VStack( spacing: 5) {
            scontrino.mostraImmagine()
                .resizable()
                .scaledToFill()
                .frame(width: 90, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 15))
                
            Text(scontrino.nome)
                .font(.caption)
                .lineLimit(1)
                .fontWeight(.bold)
                .foregroundStyle(.colore2)
            Text(dataManager.calcolaTotaleScontrino(scontrino: scontrino).formattaPrezzo() + " €")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(Color.colore2)
        }
        .frame(width:100)
        .padding([.horizontal, .bottom],5)
        .padding(.top, 10)
        .cornerRadius(20)
        .shadow(color: Color.colore2.opacity(0.1), radius: 5, x: 0, y: 2)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
            .stroke(Color.colore4, lineWidth: 1)
        )
    }
}

