import UIKit

class HabitDescription: UIViewController {

    // MARK: - DATA
    var habit: HabitList?
    var themeIndex: Int = 0
    var initialStartDate: Date?

    // MARK: - UI
    @IBOutlet weak var collectionView: UICollectionView!

    // Header labels (above collectionView)
    private let pageTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Habit Insights"
        l.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        l.textColor = .label
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let pageSubtitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Understand the impact of your habit"
        l.font = UIFont.systemFont(ofSize: 15, weight: .regular)
        l.textColor = .secondaryLabel
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    enum Section {
        case header
        case info(HabitSection)
    }
    var sections: [Section] = []

    // MARK: - LIFECYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.systemGroupedBackground
        setupPageHeader()
        setupCollectionView()
        registerCells()
        configureSections()
    }

    // MARK: - SETUP
    private func setupPageHeader() {
        navigationController?.setNavigationBarHidden(false, animated: false)
        navigationItem.hidesBackButton = false

        view.addSubview(pageTitleLabel)
        view.addSubview(pageSubtitleLabel)


        NSLayoutConstraint.activate([

            pageTitleLabel.topAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 64),
            pageTitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            pageTitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            pageSubtitleLabel.topAnchor.constraint(
                equalTo: pageTitleLabel.bottomAnchor, constant: 4),
            pageSubtitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            pageSubtitleLabel.trailingAnchor.constraint(
                equalTo: view.trailingAnchor, constant: -20),
        ])
    }
    
    

    private func setupCollectionView() {
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        collectionView.collectionViewLayout = generateLayout()

        // Pin collectionView below the page subtitle
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(
                equalTo: pageSubtitleLabel.bottomAnchor, constant: 16),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }

    // MARK: - BACK
    @objc @IBAction func backTapped(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }

    private func registerCells() {
        collectionView.register(
            UINib(nibName: "HeaderCollectionViewCell", bundle: nil),
            forCellWithReuseIdentifier: "HeaderCell"
        )
        collectionView.register(
            UINib(nibName: "InfoCardsCollectionViewCell", bundle: nil),
            forCellWithReuseIdentifier: "InfoCardsCollectionViewCell"
        )
    }

    private func configureSections() {
        guard let habit = habit else { return }
        sections = [
            .header,
            .info(habit.whyItMatters),
            .info(habit.ifIgnored),
            .info(habit.parentTips),
        ]
        collectionView.reloadData()
    }

    // MARK: - LAYOUT
    private func generateLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .estimated(280)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        let group = NSCollectionLayoutGroup.vertical(layoutSize: itemSize, subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 16
        section.contentInsets = NSDirectionalEdgeInsets(
            top: 0, leading: 16, bottom: 100, trailing: 16)
        return UICollectionViewCompositionalLayout(section: section)
    }

    // MARK: - ACTIONS
    @objc @IBAction func addHabitTapped(_ sender: UIButton) {
        var presenter: UIViewController = self
        while let parent = presenter.parent { presenter = parent }
        guard presenter.presentedViewController == nil else { return }
        performSegue(withIdentifier: "habit_description_to_add_habit", sender: nil)
    }

    // MARK: - NAVIGATION
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "habit_description_to_add_habit",
            let navController = segue.destination as? UINavigationController,
            let addHabitVC = navController.topViewController as? AddHabitTableViewController
        {
            addHabitVC.mode = .edit
            addHabitVC.habitTemplate = habit
            addHabitVC.initialStartDate = initialStartDate
        }
    }
}

// MARK: - UICollectionViewDataSource & Delegate
extension HabitDescription: UICollectionViewDataSource, UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int)
        -> Int
    {
        return sections.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath)
        -> UICollectionViewCell
    {
        let currentSection = sections[indexPath.item]

        switch currentSection {
        case .header:
            guard
                let cell = collectionView.dequeueReusableCell(
                    withReuseIdentifier: "HeaderCell", for: indexPath) as? HeaderCollectionViewCell
            else { return UICollectionViewCell() }
            if let habit = habit { cell.configure(habit: habit, themeIndex: themeIndex) }
            return cell

        case .info(let sectionData):
            guard
                let cell = collectionView.dequeueReusableCell(
                    withReuseIdentifier: "InfoCardsCollectionViewCell", for: indexPath)
                    as? InfoCardsCollectionViewCell
            else { return UICollectionViewCell() }
            cell.configure(section: sectionData)
            return cell
        }
    }
}
