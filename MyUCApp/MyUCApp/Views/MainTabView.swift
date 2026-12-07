
import SwiftUI

struct MainTabView: View {
    
    @State private var selected: Int = 0
    
    var body: some View {
        TabView(selection: $selected) {
            HomeRecordView()
                .tabItem {
                    Image(systemName: "apple.logo")
                }
                .tag(0)
            MedicationAddFlowView()
                .tabItem {
                    Image(systemName: "pill")
                }
                .tag(1)
        }
    }
}

#Preview {
    MainTabView()
}
