import SwiftUI
import SwiftData

@main
struct PriceAidApp: App {

    var body: some Scene {
        WindowGroup {
            ContentView()
                .background(.colore2)
        }
        .modelContainer(for: DataManager.self)
    }
}



/**
 * Estensione di Double utile per stampare il numero Double con la virgola
 * anzichè con il punto come separatore decimale
 */
extension Double {
    func formattaPrezzo(locale: Locale = Locale(identifier: "it_IT")) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        formatter.locale = locale
        
        return formatter.string(from: NSNumber(value: self)) ?? String(format: "%.2f", self)
    }
}
