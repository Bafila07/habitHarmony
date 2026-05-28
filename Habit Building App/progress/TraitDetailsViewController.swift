import UIKit

final class TraitDetailsViewController: UIViewController {

    private let progressManager = ProgressManager.shared
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private var summaries: [CategoryProgressSummary] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Trait Details"
        view.backgroundColor = AppTheme.background
        setupTableView()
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

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "TraitCell")
        tableView.backgroundColor = AppTheme.background
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func observeHabitChanges() {
        NotificationCenter.default.addObserver(self, selector: #selector(habitDataChanged), name: .habitDataDidChange, object: nil)
    }

    private func reloadData() {
        summaries = progressManager.topCategorySummaries()
        tableView.reloadData()
    }

    @objc private func habitDataChanged() {
        reloadData()
    }
}

extension TraitDetailsViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        summaries.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TraitCell", for: indexPath)
        let summary = summaries[indexPath.row]
        var content = cell.defaultContentConfiguration()
        content.text = summary.displayTitle
        content.secondaryText = insight(for: summary)
        content.image = UIImage(systemName: "chart.bar.fill")
        content.imageProperties.tintColor = summary.color
        content.prefersSideBySideTextAndSecondaryText = false
        cell.contentConfiguration = content
        cell.accessoryView = percentageLabel(for: summary)
        return cell
    }

    private func percentageLabel(for summary: CategoryProgressSummary) -> UILabel {
        let label = UILabel()
        label.text = "\(Int(summary.percent.rounded()))%"
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        label.textColor = summary.color
        return label
    }

    private func insight(for summary: CategoryProgressSummary) -> String {
        switch summary.percent {
        case 80...100:
            return "Strong consistency across tracked days."
        case 50..<80:
            return "Good base. A little steadier practice will lift this."
        case 1..<50:
            return "Needs easier daily cues and follow-through."
        default:
            return "No completed habit days are linked yet."
        }
    }
}
