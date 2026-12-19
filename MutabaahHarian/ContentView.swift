import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = MutabaahViewModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TabView(selection: $viewModel.selectedTab) {
            NavigationStack {
                DailyView(viewModel: viewModel)
            }
            .tabItem {
                Label("Hari Ini", systemImage: "checkmark.circle.fill")
            }
            .tag(MutabaahTab.daily)

            NavigationStack {
                ReportView(viewModel: viewModel)
            }
            .tabItem {
                Label("Rapot", systemImage: "chart.bar.fill")
            }
            .tag(MutabaahTab.report)

            NavigationStack {
                ManageHabitsView(viewModel: viewModel)
            }
            .tabItem {
                Label("Amalan", systemImage: "checklist")
            }
            .tag(MutabaahTab.habits)
        }
        .tint(MutabaahPalette.emeraldPrimary)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                viewModel.refresh()
            }
        }
    }
}
