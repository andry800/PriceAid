import SwiftUI

/**
 * View che, a seconda della situazione, mostra:
 * - la schermata per selezionare/fare la foto dello scontrino;
 * - l'immagine dello scontrino;
 *
 * In aggiunta vengono mostrati anche i relativi button che servono per
 * effettuare tali operazioni
 *
 */
struct ImmagineScansioneVIEW: View {
    
    @Binding var immagineScontrino: UIImage?
    @Binding var tipoRisorsa: UIImagePickerController.SourceType
    @Binding var isMediaSheetShown: Bool
    @Binding var isProcessing: Bool
    @Binding var isImmagineFullScreen: Bool
    @Binding var errore: MessaggioErrore?
    
    @Binding var scontrinoNuovo: Scontrino?
    @Binding var prodottiNuovi: [Prodotto]
    @Binding var righeScontrinoNuove: [RigaScontrino]
    @Binding var sinonimiNuovi: [Sinonimo]
    @Binding var prodottiRilevati: [ScansionaManager.ProdottoRiconosciuto]
    
    
    // Variabili di stato che servono a gestire le animazioni
    @State private var isImageHovered = false
    @State private var isAnimating = false
    
    var body: some View {
        VStack {
            
            contenitoreImmagine
            
            HStack{
                Spacer()
                if immagineScontrino == nil {
                    bottoniSelezionaImmagine
                } else {
                   bottoneReset
                }
                Spacer()
            }
        }
        .padding([.horizontal, .top], 10)
        .padding(.bottom, 20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.8))
                .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.colore4.opacity(0.5), lineWidth: 2)
        )
        .padding([.horizontal, .top], 20)
        .padding(.bottom, 10)

    }
    
    
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /************************************************** View di supporto ****************************************/
    
    /**
     * Contenitore dell'immagine
     *
     */
    private var contenitoreImmagine: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 25)
                .fill(Color.white.opacity(0.1))
                .shadow(color: .gray.opacity(0.2), radius: 10, x: 0, y: 5)
            
            Group {
                if let immagineScontrino = immagineScontrino {
                    ScrollView{
                        Image(uiImage: immagineScontrino)
                            .resizable()
                            .scaledToFit()
                            .cornerRadius(25)
                            .overlay(
                                RoundedRectangle(cornerRadius: 25)
                                    .stroke(Color.colore4, lineWidth: 3)
                                    .opacity(isImageHovered ? 1 : 0)
                            )
                            .onTapGesture {
                                withAnimation(.spring()) {
                                    isImmagineFullScreen = true
                                }
                            }
                            .onHover { hovering in
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    isImageHovered = hovering
                                }
                            }
                    }
                    .scrollIndicators(.hidden)
                    .cornerRadius(25)
                    
                } else {
                    placeholderView
                }
            }
            .padding(.vertical, 15)
        }
        .aspectRatio(3/4, contentMode: .fill)
        .frame(maxWidth: 300)
    }
    
    /**
     * Parte mostrata nel contenitore immagine quando non è ancora  presente un'immagine
     */
    private var placeholderView: some View {
        VStack(spacing: 15) {
            Image(systemName: "doc.text.viewfinder")
                .font(.system(size: 60))
                .foregroundStyle(.colore4)
                .rotationEffect(.degrees(isAnimating ? 360 : 0))
                .animation(Animation.linear(duration: 10).repeatForever(autoreverses: false), value: isAnimating)
                .onAppear { isAnimating = true }
            Text("Nessuna immagine selezionata")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
    }
    
    /**
     * Bottoni presenti quando l'immagine non è presente per permettere di inserirla
     */
    private var bottoniSelezionaImmagine: some View {
        VStack(spacing: 20) {
            Text("Seleziona immagine")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(.colore4)
            
            HStack(spacing: 35) {
                bottoneSeleziona(title: "Galleria", icon: "photo.on.rectangle.angled", action: { selezionaRisorsa(.photoLibrary) })
                
                bottoneSeleziona(title: "Camera", icon: "camera", action: { selezionaRisorsa(.camera) })
            }
        }
    }
    
    /**
     * Funzione di supporto per bottoniSelezionaImmagine (view precedente)
     * Restituisce un button con le caratteristiche richieste
     *
     */
    private func bottoneSeleziona(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 28))
                Text(title)
                    .fontWeight(.semibold)
                    .font(.subheadline)
            }
            .frame(width: 130)
            .padding(.vertical, 15)
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color.colore4)
                    .shadow(color: .colore4.opacity(0.3), radius: 5, x: 0, y: 3)
            )
            .foregroundStyle(.white)
        }
        .buttonStyle(AnimazioniBottoni())
    }
    /**
     * Funzione di supporto per avviare la selezione dell'immagine una volta
     * cliccato il button
     */
    private func selezionaRisorsa(_ source: UIImagePickerController.SourceType) {
        tipoRisorsa = source
        isMediaSheetShown = true
        isProcessing = true
    }
    
    
    
    /**
     * Bottone presente dopo l'inserimento dell'immagine.
     * Permette di rimuovere l'immagine e tutte le informazioni
     */
    private var bottoneReset: some View {
        Button(action: {
            withAnimation(.spring()) {
                scontrinoNuovo?.eliminaImmagineScontrino()
                DataManager.cancellaDati(
                    immagineScontrino: $immagineScontrino,
                    scontrinoNuovo: $scontrinoNuovo,
                    prodottiNuovi: $prodottiNuovi,
                    righeScontrinoNuove: $righeScontrinoNuove,
                    prodottiRilevati: $prodottiRilevati,
                    sinonimiNuovi: $sinonimiNuovi
                )
            }
        }) {
            HStack {
                Image(systemName: "arrow.counterclockwise")
                Text("Reset")
                    .fontWeight(.semibold)
            }
            .padding(.horizontal, 25)
            .padding(.vertical, 12)
            .background(
                Capsule()
                    .fill(Color.colore4)
                    .shadow(color: .red.opacity(0.3), radius: 5, x: 0, y: 3)
            )
            .foregroundStyle(.white)

        }
        .buttonStyle(AnimazioniBottoni())
        .disabled(isProcessing)
    }
    

}




