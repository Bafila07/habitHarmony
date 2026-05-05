import UIKit
import DGCharts

final class TraitDetailsViewController: UIViewController {

    private let progressManager = ProgressManager.shared
    private let chartView = BarChartView()
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private var traits: [TraitProgressSummary] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Trait Details"
        view.backgroundColor = .systemBackground
        setupChart()
        setupTableView()
        reloadData()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadData()
    }

    private func setupChart() {
        chartView.translatesAutoresizingMaskIntoConstraints = false
        chartView.backgroundColor = .secondarySystemBackground
        chartView.layer.cornerRadius = 8
        chartView.layer.cornerCurve = .continuous
        chartView.rightAxis.enabled = false
        chartView.leftAxis.axisMinimum = 0
        chartView.leftAxis.axisMaximum = 100
        chartView.leftAxis.gridColor = .systemGray5
        chartView.xAxis.labelPosition = .bottom
        chartView.xAxis.drawGridLinesEnabled = false
        chartView.legend.enabled = false
        chartView.doubleTapToZoomEnabled = false
        chartView.pinchZoomEnabled = false
        chartView.animate(yAxisDuration: 0.6)

        view.addSubview(chartView)

        NSLayoutConstraint.activate([
            chartView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            chartView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            chartView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            chartView.heightAnchor.constraint(equalToConstant: 260)
        ])
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "TraitCell")

        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: chartView.bottomAnchor, constant: 12),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func reloadData() {
        traits = progressManager.traitSummaries()
        configureChart()
        tableView.reloadData()
    }

    private func configureChart() {
        let entries = traits.enumerated().map { index, trait in
            BarChartDataEntry(x: Double(index), y: trait.percent)
        }

        let set = BarChartDataSet(entries: entries, label: "")
        set.colors = traits.map { color(for: $0.percent) }
        set.valueFont = UIFont.systemFont(ofSize: 10, weight: .semibold)
        set.valueFormatter = PercentValueFormatter()

        let data = BarChartData(dataSet: set)
        data.barWidth = 0.55
        chartView.data = data
        chartView.xAxis.valueFormatter = IndexAxisValueFormatter(values: traits.map(\.trait))
        chartView.xAxis.granularity = 1
        chartView.xAxis.labelRotationAngle = -35
        chartView.notifyDataSetChanged()
    }

    private func color(for percent: Double) -> UIColor {
        switch percent {
        case 80...100:
            return .systemGreen
        case 50..<80:
            return UIColor(red: 0.09, green: 0.40, blue: 0.86, alpha: 1.0)
        case 1..<50:
            return .systemOrange
        default:
            return .systemGray3
        }
    }
}

extension TraitDetailsViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        traits.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TraitCell", for: indexPath)
        let trait = traits[indexPath.row]
        var content = cell.defaultContentConfiguration()

        content.text = trait.trait
        content.secondaryText = insight(for: trait)
        content.image = UIImage(systemName: "chart.bar.fill")
        content.imageProperties.tintColor = color(for: trait.percent)
        content.prefersSideBySideTextAndSecondaryText = false

        cell.contentConfiguration = content
        cell.accessoryView = percentageLabel(for: trait.percent)
        return cell
    }

    private func percentageLabel(for percent: Double) -> UILabel {
        let label = UILabel()
        label.text = "\(Int(percent.rounded()))%"
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        label.textColor = color(for: percent)
        return label
    }

    private func insight(for trait: TraitProgressSummary) -> String {
        guard trait.totalHabits > 0 else {
            return "No active habits are linked yet"
        }

        switch trait.percent {
        case 80...100:
            return "Strong pattern across \(trait.totalHabits) tracked days"
        case 50..<80:
            return "Good base. A little steadier practice will lift this"
        default:
            return "Needs parent attention and easier daily cues"
        }
    }
}

private final class PercentValueFormatter: ValueFormatter {
    func stringForValue(_ value: Double, entry: ChartDataEntry, dataSetIndex: Int, viewPortHandler: ViewPortHandler?) -> String {
        "\(Int(value.rounded()))%"
    }
}
