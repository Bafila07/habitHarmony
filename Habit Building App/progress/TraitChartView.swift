//
//  TraitChartView.swift
//  Habit Building App
//
//  Created by GEU on 24/04/26.
//

import UIKit
import DGCharts

final class TraitChartView: UIView {

    private let chartView: HorizontalBarChartView = {
        let chart = HorizontalBarChartView()
        chart.translatesAutoresizingMaskIntoConstraints = false
        return chart
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        configureChart()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        addSubview(chartView)

        NSLayoutConstraint.activate([
            chartView.topAnchor.constraint(equalTo: topAnchor),
            chartView.bottomAnchor.constraint(equalTo: bottomAnchor),
            chartView.leadingAnchor.constraint(equalTo: leadingAnchor),
            chartView.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }

    private func configureChart() {
        chartView.rightAxis.enabled = false

        let leftAxis = chartView.leftAxis
        leftAxis.axisMinimum = 0

        chartView.xAxis.labelPosition = .bottom
        chartView.xAxis.drawGridLinesEnabled = false

        chartView.legend.enabled = false
        chartView.chartDescription.enabled = false

        chartView.animate(yAxisDuration: 1.0)
    }
}

extension TraitChartView {

    func configure(with data: [String: Double]) {

        let sorted = data.sorted { $0.value > $1.value }

        let entries: [BarChartDataEntry] = sorted.enumerated().map {
            BarChartDataEntry(x: Double($0.offset), y: $0.element.value)
        }

        let dataSet = BarChartDataSet(entries: entries, label: "Traits")
        dataSet.colors = [UIColor(red: 0.09, green: 0.40, blue: 0.86, alpha: 1.0)]


        let chartData = BarChartData(dataSet: dataSet)
        chartData.barWidth = 0.6

        chartView.data = chartData

        // X Axis Labels (Trait Names)
        chartView.xAxis.valueFormatter = IndexAxisValueFormatter(
            values: sorted.map { $0.key }
        )

        chartView.notifyDataSetChanged()
    }
}
