import SwiftUI

struct ReportView: View {
    @ObservedObject var viewModel: MutabaahViewModel

    var body: some View {
        VStack(spacing: 0) {
            Picker("Periode Rapot", selection: $viewModel.selectedReportPeriod) {
                ForEach(ReportPeriod.allCases) { period in
                    Text(period.rawValue).tag(period)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(MutabaahPalette.alabasterBg)

            switch viewModel.selectedReportPeriod {
            case .weekly:
                WeeklyView(viewModel: viewModel)
            case .monthly:
                MonthlyView(viewModel: viewModel)
            case .yearly:
                YearlyView(viewModel: viewModel)
            }
        }
        .background(MutabaahPalette.alabasterBg.ignoresSafeArea())
        .navigationTitle("Rapot Mutabaah")
        .navigationBarTitleDisplayMode(.inline)
    }
}
