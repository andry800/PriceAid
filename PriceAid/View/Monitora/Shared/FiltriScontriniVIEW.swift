import SwiftUI

struct FiltriScontriniVIEW: View {
    
    @Binding var filtro: Filtro
    @Binding var ordinamento: Ordinamento
    @Binding var filtroNegozio: Negozio?
    @Binding var rangeData: ClosedRange<Date>?
    @Binding var rangePrezzo: ClosedRange<Double>?
    @Environment(\.dismiss) var dismiss
    
    @State private var filtroTemp: Filtro
    @State private var ordinamentoTemp: Ordinamento
    @State private var filtroNegozioTemp: Negozio?
    
    @State private var mostraSelezionatoreData: Bool
    @State private var dataInizio: Date
    @State private var dataFine: Date
    
    @State private var usaFiltroPrezzi: Bool
    @State private var prezzoMinimo: Double
    @State private var prezzoMassimo: Double
    
    init(filtro: Binding<Filtro>, ordinamento: Binding<Ordinamento>, filtroNegozio: Binding<Negozio?>, rangeData: Binding<ClosedRange<Date>?>, rangePrezzo: Binding<ClosedRange<Double>?>) {
        self._filtro = filtro
        self._ordinamento = ordinamento
        self._filtroNegozio = filtroNegozio
        self._rangeData = rangeData
        self._rangePrezzo = rangePrezzo
        
        self._filtroTemp = State(initialValue: filtro.wrappedValue)
        self._ordinamentoTemp = State(initialValue: ordinamento.wrappedValue)
        self._filtroNegozioTemp =  State(initialValue: filtroNegozio.wrappedValue)
        
        let rangeDataIniziale = rangeData.wrappedValue
        self._mostraSelezionatoreData = State(initialValue: rangeDataIniziale != nil)
        self._dataInizio = State(initialValue: rangeDataIniziale?.lowerBound ?? Date())
        self._dataFine = State(initialValue: rangeDataIniziale?.upperBound ?? Date())
        
        let rangePrezzoIniziale = rangePrezzo.wrappedValue
        self._usaFiltroPrezzi = State(initialValue: rangePrezzoIniziale != nil)
        self._prezzoMinimo = State(initialValue: rangePrezzoIniziale?.lowerBound ?? 0)
        self._prezzoMassimo = State(initialValue: rangePrezzoIniziale?.upperBound ?? 0)
        
    }
    
    
    var body: some View {
        NavigationView {
            Form {
                Group{
                    criteriOrdina
                    filtroPerNegozio
                    filtroPerData
                    filtroPerPrezzo

                }
                .listRowBackground(Color.colore1)
                .listRowSeparator(.hidden)
                
                buttonReset
                
            }
            .background(Color.colore2)
            .scrollContentBackground(.hidden)
            .foregroundColor(.colore2)
            .tint(.colore2)
            .navigationBarItems(leading: Text("Filtri e Ordinamento")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(.colore4)
                .padding(.leading, 30),
                                
                                trailing: Button("Applica") {
                filtro = filtroTemp
                ordinamento = ordinamentoTemp
                filtroNegozio = filtroNegozioTemp
                if mostraSelezionatoreData && dataInizio <= dataFine {
                    rangeData = dataInizio...dataFine
                } else {
                    rangeData = nil
                }
                
                if usaFiltroPrezzi && prezzoMinimo <= prezzoMassimo {
                    rangePrezzo = prezzoMinimo...prezzoMassimo
                } else {
                    rangePrezzo = nil
                }
                
                dismiss()
            }
                .foregroundStyle(.colore1))
        }
    }
    
    
    
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /****************************************************************************************************************/
    /************************************************** View di supporto ****************************************/

    private var criteriOrdina: some View {
        
        Section(
            header: Text("Ordina per")
                .foregroundStyle(.colore1)
                .fontWeight(.bold)
        ){
            Picker("Criterio", selection: $filtroTemp) {
                ForEach(Filtro.allCases, id: \.self) { filtro in
                    Text(filtro.nomeFiltro)
                        .tag(filtro)
                }
            }
            .pickerStyle( SegmentedPickerStyle())
            .colorMultiply(.colore4)
            
            
            
            Picker("Ordine", selection: $ordinamentoTemp) {
                ForEach(Ordinamento.allCases, id: \.self) { ordine in
                    Text(ordine.nomeOrdinamento).tag(ordine)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            .colorMultiply(.colore4)
            
        }
        
    }
    private var filtroPerNegozio: some View {
        Section(
            header: Text("Filtra per negozio")
                .foregroundStyle(.colore1)
                .fontWeight(.bold)
        ) {
            Picker("Negozio", selection: $filtroNegozioTemp) {
                Text("Tutti").tag(Negozio?.none)
                ForEach(Negozio.allCases, id: \.self) { negozio in
                    Text(negozio.rawValue).tag(Optional(negozio))
                }
            }
            .pickerStyle(MenuPickerStyle())
        }
        
        
    }
    private var filtroPerData: some View {
        Section(
            header: Text("Filtra per data")
                .foregroundStyle(.colore1)
                .fontWeight(.bold)
        ) {
            Toggle("Abilita filtro data", isOn: $mostraSelezionatoreData.animation())
            
            if mostraSelezionatoreData {
                DatePicker("Da", selection: $dataInizio, displayedComponents: .date)
                DatePicker("A", selection: $dataFine, displayedComponents: .date)
            }
        }
    }
    private var filtroPerPrezzo: some View {
        
        Section(
            header: Text("Filtra per prezzo")
                .foregroundStyle(.colore1)
                .fontWeight(.bold)
        ) {
            Toggle("Abilita filtro prezzo", isOn: $usaFiltroPrezzi.animation())
            
            if usaFiltroPrezzi {
                HStack {
                    Text("Prezzo minimo: €")
                    TextField("Prezzo minimo", text: Binding(
                        get: { prezzoMinimo.formattaPrezzo() },
                        set: { if let value = Double($0.replacingOccurrences(of: ",", with: ".")) {
                            prezzoMinimo = value
                        } }
                    ))
                    .keyboardType(.decimalPad)
                    .padding(5)
                    .background(.white)
                    .frame(width: 80)
                    .cornerRadius(30)
                    
                    
                    Spacer()
                }
                HStack {
                    Text("Prezzo massimo: €")
                    TextField("Prezzo massimo", text: Binding(
                        get: { prezzoMassimo.formattaPrezzo() },
                        set: { if let value = Double($0.replacingOccurrences(of: ",", with: ".")) {
                            prezzoMassimo = value
                        } }
                    ))
                    .keyboardType(.decimalPad)
                    .padding(5)
                    .background(.white)
                    .frame(width: 80)
                    .cornerRadius(40)
                    Spacer()
                }
            }
        }
        
        
        
        
        
    }
    private var buttonReset: some View {
        Section() {
            HStack{
                Spacer()
                Button("Reset"){
                    
                    filtroTemp = Filtro.date
                    ordinamentoTemp = Ordinamento.decrescente
                    filtroNegozioTemp = nil
                    
                    mostraSelezionatoreData = false
                    dataInizio =  Date()
                    dataFine = Date()
                    
                    usaFiltroPrezzi = false
                    prezzoMinimo = 0
                    prezzoMassimo = 0
                    
                    
                    
                }
                .foregroundColor(.colore1)
                .font(.title3)
                .fontWeight(.bold)
                .padding(.horizontal, 25)
                .padding(.vertical, 15)
                .background(
                    RoundedRectangle(cornerRadius: 15)
                        .fill(Color.colore4)
                    
                )
                
                Spacer()
            }
            
        }
        .listRowBackground(Color.colore2)
        
    }

}


/****************************************************************************************************************/
/****************************************************************************************************************/
/****************************************************************************************************************/
/************************************************** Enum di supporto ****************************************/

enum Filtro: CaseIterable {
        case date, total, name
        
        var nomeFiltro: String {
            switch self {
            case .date: return "Data"
            case .total: return "Totale"
            case .name: return "Nome"
            }
        }
        
        func ordina(_ s1: Scontrino, _ s2: Scontrino, dataManager: DataManager, order: Ordinamento) -> Bool {
            let crescente: Bool = order == .crescente
            switch self {
            case .date:
                return crescente ? (s1.data < s2.data) : (s1.data > s2.data)
            case .total:
                let total1 = dataManager.calcolaTotaleScontrino(scontrino: s1)
                let total2 = dataManager.calcolaTotaleScontrino(scontrino: s2)
                return crescente ? (total1 < total2) : (total1 > total2)
            case .name:
                return crescente ? (s1.nome < s2.nome) : (s1.nome > s2.nome)
            }
        }
}

enum Ordinamento: CaseIterable {
    case crescente, decrescente
    
    var nomeOrdinamento: String {
        switch self {
        case .crescente: return "Crescente"
        case .decrescente: return "Decrescente"
        }
    }
    
    
}




