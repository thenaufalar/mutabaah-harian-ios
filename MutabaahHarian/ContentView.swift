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
                WeeklyView(viewModel: viewModel)
            }
            .tabItem {
                Label("Mingguan", systemImage: "chart.bar.fill")
            }
            .tag(MutabaahTab.weekly)

            NavigationStack {
                MonthlyView(viewModel: viewModel)
            }
            .tabItem {
                Label("Bulanan", systemImage: "calendar")
            }
            .tag(MutabaahTab.monthly)
        }
        .tint(MutabaahPalette.emeraldPrimary)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                viewModel.refresh()
            }
        }
    }
}
