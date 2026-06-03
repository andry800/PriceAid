import SwiftUI

struct ImmagineFullScreenVIEW: View {
    let immagine: UIImage
    @Binding var isImmagineFullScreen: Bool
    
    // Stati per gestire la visualizzazione dell'immagine
    @State private var scala: CGFloat = 1.0
    @State private var ultimaScala: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var ultimoOffset: CGSize = .zero
    @GestureState private var ingrandimento = 1.0
    
    let scalaMin: CGFloat = 1.0
    let scalaMax: CGFloat = 5.0
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                
                Image(uiImage: immagine)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .scaleEffect(scala * ingrandimento)
                    .offset(offset)
                    .gesture(
                        SimultaneousGesture(
                            MagnificationGesture()
                                .updating($ingrandimento) { value, state, _ in
                                    state = value
                                }
                                .onEnded { value in
                                    scala = min(max(scala * value, scalaMin), scalaMax)
                                },
                            DragGesture()
                                .onChanged { value in
                                    let newOffset = CGSize(
                                        width: ultimoOffset.width + value.translation.width,
                                        height: ultimoOffset.height + value.translation.height
                                    )
                                    offset = limitaOffset(newOffset, in: geometry.size)
                                }
                                .onEnded { _ in
                                    ultimoOffset = offset
                                }
                        )
                    )
                    .gesture(
                        TapGesture(count: 2)
                            .onEnded {
                                withAnimation(.spring()) {
                                    if scala > scalaMin {
                                        scala = scalaMin
                                        offset = .zero
                                        ultimoOffset = .zero
                                    } else {
                                        scala = min(scalaMax, 3.0)
                                    }
                                }
                            }
                    )
                
                VStack {
                    HStack {
                        Spacer()
                        bottoneChiusura
                    }
                    Spacer()
                }
            }
            .background(.colore3.opacity(0.2))
        }
        .statusBar(hidden: true)
    }
    
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /************************************************** View di supporto ****************************************/
    
    private var bottoneChiusura: some View {
        Button(action: {
            withAnimation(.spring()) {
                isImmagineFullScreen = false
            }
        }) {
            Image(systemName: "xmark.circle.fill")
                .font(.system(size: 30))
                .foregroundStyle(.white)
                .padding()
                .background(Color.black.opacity(0.6))
                .clipShape(Circle())
        }
        .padding()
    }
    
    private func limitaOffset(_ offset: CGSize, in size: CGSize) -> CGSize {
        let maxOffsetX = max(0, (size.width * (scala - 1)) / 2)
        let maxOffsetY = max(0, (size.height * (scala - 1)) / 2)
        
        return CGSize(
            width: offset.width.blocca(to: -maxOffsetX...maxOffsetX),
            height: offset.height.blocca(to: -maxOffsetY...maxOffsetY)
        )
    }
}

extension Comparable {
    func blocca(to limits: ClosedRange<Self>) -> Self {
        return min(max(self, limits.lowerBound), limits.upperBound)
    }
}

