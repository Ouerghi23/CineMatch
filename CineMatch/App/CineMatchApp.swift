import SwiftUI
import Firebase


@main
struct CineMatchApp: App {
  
    
    init() {
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            
                ContentView()
            
        }
    }
}
