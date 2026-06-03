import Foundation

enum Negozio: String, Codable, CaseIterable {
    case Sole365, Conad, QuiDiscount = "Qui Discount"
    
    var logo: String {
        switch self {
        case .Sole365:
            return "logo_sole365"
        case .Conad:
            return "logo_conad"
        case .QuiDiscount:
            return "logo_quidiscount"
        }
    }
}
