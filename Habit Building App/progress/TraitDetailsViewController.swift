import UIKit
import DGCharts

final class TraitDetailsViewController: UIViewController {

    private let progressManager = ProgressManager.shared
    private let chartView = BarChartView()
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let emptyLabel = UILabel()
    private var traits: [TraitProgressSummary] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Trait Details"
        view.backgroundColor = AppTheme.background
        setupChart()
        setupTableView()
        setupEmptyLabel()
        observeHabitChanges()
        reloadData()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadData()
    }

    private func setupChart() {
        chartView.translatesAutoresizingMaskIntoConstraints = false
        chartView.backgroundColor = AppTheme.cardBackground
        chartView.layer.cornerRadius = 16
        chartView.layer.cornerCurve = .continuous
        chartView.layer.borderWidth = 1
        chartView.layer.borderColor = AppTheme.cardBorder.cgColor
        chartView.rightAxis.enabled = false
        chartView.leftAxis.axisMinimum = 0
        chartView.leftAxis.axisMaximum = 100
        chartView.leftAxis.gridColor = AppTheme.lightGreen.withAlphaComponent(0.25)
        chartView.leftAxis.labelTextColor = AppTheme.darkGreen
        chartView.xAxis.labelPosition = .bottom
        chartView.xAxis.drawGridLinesEnabled = false
        chartView.xAxis.labelTextColor = AppTheme.darkGreen
        chartView.legend.enabled = false
        chartView.doubleTapToZoomEnabled = false
        chartView.pinchZoomEnabled = false
        chartView.chartDescription.enabled = false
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
        tableView.backgroundColor = AppTheme.background
        tableView.separatorColor = AppTheme.cardBorder

        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: chartView.bottomAnchor, constant: 12),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupEmptyLabel() {
        emptyLabel.text = "Complete habit days to see trait-level progress."
        emptyLabel.textColor = AppTheme.mutedText
        emptyLabel.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        emptyLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyLabel)

        NSLayoutConstraint.activate([
            emptyLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 28),
            emptyLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -28),
            emptyLabel.centerYAnchor.constraint(equalTo: tableView.centerYAnchor)
        ])
    }

    private func reloadData() {
        traits = progressManager.traitSummaries()
        configureChart()
        emptyLabel.isHidden = !traits.isEmpty
        tableView.reloadData()
    }

    private func observeHabitChanges() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(habitDataChanged),
            name: .habitDataDidChange,
            object: nil
        )
    }

    @objc private func habitDataChanged() {
        reloadData()
    }

    private func configureChart() {
        guard !traits.isEmpty else {
            chartView.data = nil
            chartView.notifyDataSetChanged()
            return
        }

        let entries = traits.enumerated().map { index, trait in
            BarChartDataEntry(x: Double(index), y: trait.percent)
        }

        let set = BarChartDataSet(entries: entries, label: "")
        set.colors = traits.map { color(for: $0.percent) }
        set.valueFont = UIFont.systemFont(ofSize: 10, weight: .semibold)
        set.valueTextColor = AppTheme.darkGreen
        set.valueFormatter = PercentValueFormatter()

        let data = BarChartData(dataSet: set)
        data.barWidth = 0.55
        chartView.data = data
        chartView.xAxis.valueFormatter = IndexAxisValueFormatter(values: traits.map(\.trait))
        chartView.xAxis.granularity = 1
        chartView.xAxis.labelRotationAngle = -35
        chartView.xAxis.labelCount = traits.count
        chartView.notifyDataSetChanged()
    }

    private func color(for percent: Double) -> UIColor {
        switch percent {
        case 80...100:
            return AppTheme.primaryGreen
        case 50..<80:
            return AppTheme.darkGreen
        case 1..<50:
            return AppTheme.warning
        default:
            return AppTheme.neutral
        }
    }
}

extension TraitDetailsViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        traits.count
    }

    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TraitCell", for: indexPath)
        let trait = traits[indexPath.row]
        var content = cell.defaultContentConfiguration()

        content.text = trait.trait
        content.secondaryText = insight(for: trait)
        content.image = UIImage(systemName: "chart.bar.fill")
        content.imageProperties.tintColor = color(for: trait.percent)
        content.prefersSideBySideTextAndSecondaryText = false

        cell.backgroundColor = AppTheme.cardBackground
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

        let habitText = trait.totalHabits == 1 ? "1 habit" : "\(trait.totalHabits) habits"
        let weightText = "\(Int(trait.averageWeight.rounded()))% avg weight"

        switch trait.percent {
        case 80...100:
            return "Strong pattern across \(habitText) • \(weightText)"
        case 50..<80:
            return "Good base across \(habitText) • \(weightText)"
        default:
            return "Needs simpler cues across \(habitText) • \(weightText)"
        }
    }
}

private final class PercentValueFormatter: ValueFormatter {
    func stringForValue(_ value: Double,
                        entry: ChartDataEntry,
                        dataSetIndex: Int,
                        viewPortHandler: ViewPortHandler?) -> String {
        "\(Int(value.rounded()))%"
    }
}
