import SwiftUI
import SwiftData

struct ContentView: View {
    
    @Environment(\.modelContext) private var modelContext
    @Query private var dataManagers: [DataManager]
    private var dataManager: DataManager {
        if let managerEsistente = dataManagers.first {
            return managerEsistente
        } else {
            let nuovoManager = DataManager()
            modelContext.insert(nuovoManager)
            return nuovoManager
        }
    }
    
    
    @State var selection: Int = 1

    
    var body: some View {
        TabView(selection: $selection){
            
            Group{
                ScansionaVIEW()
                    .tabItem {
                        Label("Scansione", systemImage: "camera")
                            .foregroundStyle(.colore4)
                        
                    }.tag(0)
                
                
                MonitoraVIEW()
                    .tabItem {
                        Label("Monitora", systemImage: "list.bullet")
                            .foregroundStyle(.colore4)
                    }.tag(1)
                
                PanoramicaVIEW()
                    .tabItem {
                        Label("Panoramica", systemImage: "chart.line.uptrend.xyaxis")
                            .foregroundStyle(.colore4)
                    }.tag(2)
            }
            .tint(.colore3)
            
            
            
        }
        .edgesIgnoringSafeArea(.all)
        .onAppear{
            UITabBar.appearance().backgroundColor = .colore1
            UITabBar.appearance().barTintColor = UIColor(.colore1)
        }
        .tint(.colore4)
        .environment(dataManager)
    }


}

