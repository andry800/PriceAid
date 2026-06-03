import SwiftUI

/**
 * Struct che permette di selezionare l'immagine
 *
 */
struct SelezionaImmagineVIEW: UIViewControllerRepresentable {
    
    @Binding var immagine: UIImage?
    @Binding var isMediaSheetShown: Bool
    @Binding var tipoRisorsa: UIImagePickerController.SourceType
    @Binding var isProcessing: Bool
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {
        if uiViewController.sourceType != tipoRisorsa {
            uiViewController.sourceType = tipoRisorsa
        }
    }
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let selezionaImmagine = UIImagePickerController()
        selezionaImmagine.sourceType = tipoRisorsa
        selezionaImmagine.delegate = context.coordinator
        return selezionaImmagine
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: SelezionaImmagineVIEW
        
        init(_ selezionaImmagine: SelezionaImmagineVIEW) {
            self.parent = selezionaImmagine
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.immagine = image
                parent.isProcessing = true  // Inizia l'elaborazione solo se un'immagine è stata selezionata
            } else {
                parent.isProcessing = false  // Se per qualche motivo non c'è un'immagine, non elaboriamo
            }
            parent.isMediaSheetShown = false
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.isMediaSheetShown = false
            parent.isProcessing = false  // Se l'utente annulla, non dobbiamo elaborare nulla
        }
    }
}

