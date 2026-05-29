import UIKit

final class ProgressViewController: UIViewController {

    @IBOutlet private weak var progressScrollView: UIScrollView!
    @IBOutlet private weak var contentStackView: UIStackView!
    @IBOutlet private weak var chartContainerView: UIView!
    @IBOutlet private weak var collectionView: UICollectionView!

    private let traitChartView = TraitChartView()
    private let gridInsets = UIEdgeInsets(top: 12, left: 16, bottom: 16, right: 16)
    private let gridSpacing: CGFloat = 12

    private let headerView = UIView()
    private let headerTitleLabel = UILabel()
    private let headerMetricLabel = UILabel()
    private let headerChevron = UIImageView()

    private let progressManager = ProgressManager.shared
    private var insights: [ProgressInsight] = []
    private var overview: ProgressOverview?
    private var didAttachHeaderToStack = false
    private var collectionViewHeightConstraint: NSLayoutConstraint?

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Progress"
        view.backgroundColor = AppTheme.background
        setupScrollableContent()
        setupChart()
        setupHeader()
        setupCollectionView()
        observeHabitChanges()
        loadData()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadData()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        collectionView.collectionViewLayout.invalidateLayout()
        updateCollectionViewHeight()
    }

    private func setupScrollableContent() {
        progressScrollView.backgroundColor = .clear
        progressScrollView.alwaysBounceVertical = true
        progressScrollView.showsVerticalScrollIndicator = true
        progressScrollView.showsHorizontalScrollIndicator = false
        progressScrollView.contentInsetAdjustmentBehavior = .automatic
        contentStackView.distribution = .fill
        contentStackView.alignment = .fill
        contentStackView.spacing = 12
    }

    private func setupChart() {
        chartContainerView.backgroundColor = AppTheme.cardBackground
        chartContainerView.layer.cornerRadius = 24
        chartContainerView.layer.cornerCurve = .continuous
        chartContainerView.layer.shadowColor = UIColor.black.cgColor
        chartContainerView.layer.shadowOpacity = 0.06
        chartContainerView.layer.shadowRadius = 12
        chartContainerView.layer.shadowOffset = CGSize(width: 0, height: 6)
        chartContainerView.layer.borderWidth = 1
        chartContainerView.layer.borderColor = AppTheme.cardBorder.cgColor

        traitChartView.translatesAutoresizingMaskIntoConstraints = false
        chartContainerView.addSubview(traitChartView)

        NSLayoutConstraint.activate([
            traitChartView.topAnchor.constraint(equalTo: chartContainerView.topAnchor),
            traitChartView.bottomAnchor.constraint(equalTo: chartContainerView.bottomAnchor),
            traitChartView.leadingAnchor.constraint(equalTo: chartContainerView.leadingAnchor),
            traitChartView.trailingAnchor.constraint(equalTo: chartContainerView.trailingAnchor)
        ])

        chartContainerView.isUserInteractionEnabled = true
        chartContainerView.addGestureRecognizer(
            UITapGestureRecognizer(target: self, action: #selector(openTraitDetails))
        )
    }

    private func setupHeader() {
        headerView.translatesAutoresizingMaskIntoConstraints = false
        headerTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        headerMetricLabel.translatesAutoresizingMaskIntoConstraints = false
        headerChevron.translatesAutoresizingMaskIntoConstraints = false

        headerTitleLabel.text = "Habit Insights"
        headerTitleLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        headerTitleLabel.textColor = AppTheme.darkGreen
        headerTitleLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        headerMetricLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 14, weight: .semibold)
        headerMetricLabel.textColor = AppTheme.mutedText
        headerMetricLabel.textAlignment = .right
        headerMetricLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        let config = UIImage.SymbolConfiguration(pointSize: 14, weight: .bold)
        headerChevron.image = UIImage(systemName: "chevron.right", withConfiguration: config)
        headerChevron.tintColor = AppTheme.darkGreen.withAlphaComponent(0.5)
        headerChevron.contentMode = .scaleAspectFit

        [headerView, headerTitleLabel, headerMetricLabel, headerChevron].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        headerView.addSubview(headerTitleLabel)
        headerView.addSubview(headerMetricLabel)
        headerView.addSubview(headerChevron)
        attachHeaderToStoryboardStackIfNeeded()

        NSLayoutConstraint.activate([
            headerTitleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 20),
            headerTitleLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),

            headerChevron.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -20),
            headerChevron.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            headerChevron.widthAnchor.constraint(equalToConstant: 12),
            headerChevron.heightAnchor.constraint(equalToConstant: 12),

            headerMetricLabel.trailingAnchor.constraint(equalTo: headerChevron.leadingAnchor, constant: -8),
            headerMetricLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            headerMetricLabel.leadingAnchor.constraint(greaterThanOrEqualTo: headerTitleLabel.trailingAnchor, constant: 12)
        ])

        let tap = UITapGestureRecognizer(target: self, action: #selector(openAllHabits))
        headerView.addGestureRecognizer(tap)
        headerView.isUserInteractionEnabled = true
        headerView.accessibilityTraits = [.button]
        headerView.accessibilityLabel = "Open all habits"
    }

    private func attachHeaderToStoryboardStackIfNeeded() {
        guard !didAttachHeaderToStack else { return }

        if let stackView = chartContainerView.superview as? UIStackView,
           collectionView.superview === stackView {
            stackView.distribution = .fill
            stackView.alignment = .fill
            stackView.spacing = 12
            stackView.insertArrangedSubview(headerView, at: 1)

            let headerHeight = headerView.heightAnchor.constraint(equalToConstant: 34)
            headerHeight.priority = .required
            headerHeight.isActive = true

            let chartHeight = chartContainerView.heightAnchor.constraint(equalToConstant: 300)
            chartHeight.priority = .defaultHigh
            chartHeight.isActive = true
        } else {
            view.addSubview(headerView)
            NSLayoutConstraint.activate([
                headerView.topAnchor.constraint(equalTo: chartContainerView.bottomAnchor, constant: 16),
                headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                headerView.heightAnchor.constraint(equalToConstant: 34),
                collectionView.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 8)
            ])
        }

        didAttachHeaderToStack = true
    }

    private func setupCollectionView() {
        collectionView.register(
            HabitProgressCell.self,
            forCellWithReuseIdentifier: HabitProgressCell.identifier
        )

        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = false
        collectionView.isScrollEnabled = false
        collectionView.contentInsetAdjustmentBehavior = .automatic
        collectionViewHeightConstraint = collectionView.heightAnchor.constraint(equalToConstant: 360)
        collectionViewHeightConstraint?.priority = .defaultHigh
        collectionViewHeightConstraint?.isActive = true

        if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.estimatedItemSize = .zero
            layout.minimumLineSpacing = gridSpacing
            layout.minimumInteritemSpacing = gridSpacing
            layout.sectionInset = gridInsets
        }

        collectionView.contentInset.top = 44
        collectionView.scrollIndicatorInsets.top = 44
    }

    private func observeHabitChanges() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(habitDataChanged),
            name: .habitDataDidChange,
            object: nil
        )
    }

    private func loadData() {
        overview = progressManager.overview()
        traitChartView.configure(with: progressManager.topCategorySummaries())
        insights = progressManager.insights()
        updateOverviewLabel()
        collectionView.reloadData()
        updateCollectionViewHeight()
        DispatchQueue.main.async { [weak self] in
            self?.updateCollectionViewHeight()
        }
    }

    private func updateOverviewLabel() {
        guard let overview else {
            headerMetricLabel.text = nil
            return
        }

        let percent = Int(overview.percent.rounded())
        headerMetricLabel.text = "\(overview.activeHabits) active - \(percent)%"
        headerView.accessibilityValue = "\(overview.activeHabits) active habits, \(percent) percent complete"
    }

    @objc private func openAllHabits() {
        openHabits(filter: .all, title: "All Habits")
    }

    private func openHabits(filter: ProgressHabitFilter, title: String) {
        let habitsViewController = AllHabitsViewController()
        habitsViewController.configure(filter: filter, title: title)
        navigationController?.pushViewController(habitsViewController, animated: true)
    }

    @objc private func openTraitDetails() {
        navigationController?.pushViewController(TraitDetailsViewController(), animated: true)
    }

    @IBAction private func chatbotTapped(_ sender: UIBarButtonItem) {
        let chatbot = ParentingAIInsightsViewController()
        let navigation = UINavigationController(rootViewController: chatbot)
        navigation.modalPresentationStyle = .pageSheet

        if let sheet = navigation.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
            sheet.selectedDetentIdentifier = .large
        }

        present(navigation, animated: true)
    }

    @objc private func habitDataChanged() {
        loadData()
    }

    private func updateCollectionViewHeight() {
        guard let collectionViewHeightConstraint else { return }

        collectionView.layoutIfNeeded()
        let contentHeight = collectionView.collectionViewLayout.collectionViewContentSize.height
        let fallbackHeight: CGFloat = insights.isEmpty ? 180 : 360
        let targetHeight = max(contentHeight, fallbackHeight)

        if abs(collectionViewHeightConstraint.constant - targetHeight) > 1 {
            collectionViewHeightConstraint.constant = targetHeight
            view.setNeedsLayout()
        }
    }
}

extension ProgressViewController: UICollectionViewDataSource, UICollectionViewDelegate {

extension ProgressViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        insights.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: HabitProgressCell.identifier,
            for: indexPath
        ) as? HabitProgressCell else {
            return UICollectionViewCell()
        }

        cell.configureInsight(insights[indexPath.item])
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let insight = insights[indexPath.item]
        openHabits(filter: insight.habitFilter, title: insight.title)
    }
}

extension ProgressViewController: UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        let availableWidth = collectionView.bounds.width - gridInsets.left - gridInsets.right

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let availableWidth = collectionView.bounds.width - gridInsets.left - gridInsets.right - gridSpacing
        if collectionView.bounds.width < 390 {
            return CGSize(width: availableWidth, height: 156)
        }

        let rawWidth = (availableWidth - gridSpacing) / 2
        let scale = max(collectionView.traitCollection.displayScale, 1)
        let width = floor(rawWidth * scale) / scale
        return CGSize(width: width, height: 166)
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {
        gridInsets
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        gridSpacing
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        gridSpacing
    }
}
