import SwiftUI

struct ScontrinoVIEW: View {
    @Environment(DataManager.self) private var dataManager: DataManager
    @Binding var scontrino: Scontrino
    
    // Stati per mostrare sheet/alert
    @State private var isModificaDettagli = false
    @State private var mostraAlertConferma = false
    @State private var testoRicerca = ""
    @State private var isImmagineFullScreen = false
    
    @State private var posizione: CGPoint = .zero
    @FocusState private var isSearchFocused: Bool
    
    // Variabile che serve quando si elimina uno scontrino per chiudere la View
    @Environment(\.presentationMode) var presentationMode
    

    
    // Prodotti presenti nello scontrino in base al testo di ricerca
    private var prodottiScontrino: [Prodotto] {
        let prodotti = dataManager.prodottiInScontrino(scontrino: scontrino)
        if testoRicerca.isEmpty {
            return prodotti
        } else {
            return prodotti.filter { $0.nome.lowercased().contains(testoRicerca.lowercased()) }
        }
    }

    var body: some View {
        NavigationStack{
            GeometryReader { geometry in
                ScrollView {
                    ScrollViewReader { scrollViewProxy in
                        VStack(spacing: 20) {
                            sezioneImmagine
                            sezioneHeader
                            sezioneDettagli
                            listaProdotti
                        }
                        .padding()
                        .background(GeometryReader { geo in
                            Color.clear.preference(key: ScrollOffsetPreferenceKey.self, value: geo.frame(in: .named("scroll")).origin)
                        })
                        .onPreferenceChange(ScrollOffsetPreferenceKey.self) { value in
                            self.posizione = value
                        }
                        .onChange(of: testoRicerca) { oldValue, newValue in
                            withAnimation {
                                scrollViewProxy.scrollTo(posizione.y, anchor: .top)
                            }
                        }
                    }
                }
                .scrollIndicators(.hidden)
                .coordinateSpace(name: "scroll")
                .gesture(
                    DragGesture().onChanged { _ in
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                )
            }
            .background( .colore2)
            .toolbarBackground(.colore1, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .navigationTitle(scontrino.nome)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack{
                        Text(scontrino.nome)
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
               ModificaScontrinoVIEW(
                scontrinoNuovo: .constant(scontrino),
                    prodottiNuovi: .constant([]),
                    righeScontrinoNuove:  .constant([]),
                    sinonimiNuovi:  .constant([]),
                    isTemporaneo: .constant(false)
                )
            }
            .fullScreenCover(isPresented: $isImmagineFullScreen) {
                ImmagineFullScreenVIEW(immagine: scontrino.getUIImage(), isImmagineFullScreen: $isImmagineFullScreen)
            }
            .alert("Attenzione!", isPresented: $mostraAlertConferma) {
                Button("Elimina", role: .destructive) {
                    dataManager.eliminaScontrino(scontrino: scontrino)
                    self.presentationMode.wrappedValue.dismiss()
                }
                Button("Cancella", role: .cancel) {}
            } message:{ Text("Sei sicuro di voler eliminare questo scontrino?")}
            
            
        }
    }

    
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /************************************************** View di supporto ****************************************/
    
    
    private var sezioneHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack{
                Text(scontrino.nome)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundStyle(.colore1)
                Spacer()
            }
            Text(scontrino.data.formatted(date: .numeric, time: .shortened))
                .foregroundStyle(.colore1)
            Text(scontrino.negozio.rawValue)
                .font(.headline)
                .foregroundStyle(.colore1)
            Text(scontrino.indirizzoNegozio)
                .font(.subheadline)
                .foregroundStyle(.colore1)
        }
        
    }

    private var sezioneImmagine: some View {
        scontrino.mostraImmagine()
            .resizable()
            .scaledToFit()
            .frame(height: 300)
            .cornerRadius(10)
            .shadow(radius: 5)
            .onTapGesture {
                isImmagineFullScreen = true
            }
    }

    private var sezioneDettagli: some View {
        VStack(alignment: .leading, spacing: 10) {
            rigaDettaglio(title: "Numero ricevuta:", value: scontrino.numeroRicevuta)
            rigaDettaglio(title: "Totale:", value: dataManager.calcolaTotaleScontrino(scontrino: scontrino).formattaPrezzo())
            rigaDettaglio(title: "Numero articoli:", value: "\(dataManager.prodottiInScontrino(scontrino: scontrino).sorted{ $0.nome < $1.nome }.count)")
        }
        .padding()
        .background(Color.colore1.opacity(0.1))
        .cornerRadius(10)
    }

    private func rigaDettaglio(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .fontWeight(.medium)
                .foregroundStyle(.colore1)
            Spacer()
            Text(value)
                .foregroundStyle(.colore1)
        }
    }

    private var listaProdotti: some View {
        VStack(spacing: 15) {
            Text("Prodotti di questo scontrino")
                .font(.title3)
                .fontWeight(.semibold)
                .padding(.leading, 10)
                .foregroundStyle(.colore1)
            
            barraRicerca
            
            ForEach(prodottiScontrino, id: \.id) { prodotto in
                VStack(spacing: 15) {
                    ForEach( dataManager.getRigheScontrino(scontrino: scontrino, prodotto: prodotto), id: \.id){ rigaScontrino in
                        NavigationLink(destination: ProdottoVIEW(prodotto: .constant(prodotto))) {
                            rigaProdotto(prodotto: prodotto, rigaScontrino: rigaScontrino)
                        }
                    }
                    
                }
            }
        }
    }

    private var barraRicerca: some View {
        TextField("Cerca prodotto", text: $testoRicerca)
            .padding(7)
            .background(Color(.systemGray6))
            .cornerRadius(8)
            .padding(.horizontal)
            .focused($isSearchFocused)
            .onSubmit {
                isSearchFocused = false
            }
    }
    private func rigaProdotto(prodotto: Prodotto, rigaScontrino: RigaScontrino) -> some View {
        HStack {
            prodotto.mostraImmagine()
                .resizable()
                .scaledToFit()
                .frame(width: 50, height: 50)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.colore4, lineWidth: 1)
                )
            
            VStack(alignment: .leading, spacing: 5) {
                Text(prodotto.nome)
                    .font(.headline)
                    .foregroundStyle(.colore1)
                Text("Quantità: \(rigaScontrino.quantita) x \(rigaScontrino.prezzoSingolo.formattaPrezzo())")
                    .font(.subheadline)
                    .foregroundStyle(.colore4)
            }
            
            Spacer()
            
            Text(rigaScontrino.prezzoTotale.formattaPrezzo())
                .fontWeight(.bold)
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



}

struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGPoint = .zero
    static func reduce(value: inout CGPoint, nextValue: () -> CGPoint) {
        value = nextValue()
    }
}

