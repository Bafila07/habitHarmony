import UIKit

final class CollaborativeActivitiesListViewController: UIViewController {

    @IBOutlet private weak var collaborativeActivitiesCollectionView: UICollectionView!

    private var allActivities: [CollaborativeActivityList] = []
    private var filteredActivities: [CollaborativeActivityList] = []
    private var selectedActivity: CollaborativeActivityList?

    private var selectedTime: String?
    private var selectedAge: String?
    private var selectedMaterial: String?
    private var sortByAgeAscending = true

    override func viewDidLoad() {
        super.viewDidLoad()
        setupData()
        setupCollectionView()
        setupFilterMenu()
        NotificationCenter.default.addObserver(self, selector: #selector(handleProgressChange), name: .collaborativeActivityProgressDidChange, object: nil)
    }

    @objc private func handleProgressChange() {
        collaborativeActivitiesCollectionView.reloadData()
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == "collaborative_to_steps" else {
            return
        }

        let vc = segue.destination as! CollaborativeActivityStepsViewController
        vc.activity = selectedActivity
    }

    private func setupData() {
        allActivities = CollaborativeDataModel.shared.getCollaborativeActivities()
        applyAdvancedFilter()
    }

    private func setupCollectionView() {
        collaborativeActivitiesCollectionView.delegate = self
        collaborativeActivitiesCollectionView.dataSource = self
        collaborativeActivitiesCollectionView.setCollectionViewLayout(
            generateCollaborativeLayout(),
            animated: false
        )
        collaborativeActivitiesCollectionView.register(
            UINib(nibName: "CollaborativeActivityListCell", bundle: nil),
            forCellWithReuseIdentifier: "collaborative_list_cell"
        )
    }

    private func setupFilterMenu() {
        let timeMenu = UIAction(
            title: "Time",
            state: selectedTime != nil ? .on : .off
        ) { [weak self] _ in
            self?.handleFilterTap(
                currentValue: self?.selectedTime,
                clearSelection: { self?.selectedTime = nil },
                showSelection: { self?.showTimeFilter() }
            )
        }

        let ageMenu = UIAction(
            title: "Age",
            state: selectedAge != nil ? .on : .off
        ) { [weak self] _ in
            self?.handleFilterTap(
                currentValue: self?.selectedAge,
                clearSelection: { self?.selectedAge = nil },
                showSelection: { self?.showAgeFilter() }
            )
        }

        let materialMenu = UIAction(
            title: "Materials",
            state: selectedMaterial != nil ? .on : .off
        ) { [weak self] _ in
            self?.handleFilterTap(
                currentValue: self?.selectedMaterial,
                clearSelection: { self?.selectedMaterial = nil },
                showSelection: { self?.showMaterialFilter() }
            )
        }

        let clear = UIAction(title: "Clear All", attributes: .destructive) { [weak self] _ in
            self?.clearFilters()
        }

        let menu = UIMenu(title: "", children: [
            timeMenu,
            ageMenu,
            materialMenu,
            UIMenu(title: "", options: .displayInline, children: [clear])
        ])

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "line.3.horizontal.decrease.circle"),
            primaryAction: nil,
            menu: menu
        )
    }

    private func handleFilterTap(
        currentValue: String?,
        clearSelection: () -> Void,
        showSelection: () -> Void
    ) {
        if currentValue != nil {
            clearSelection()
            applyAdvancedFilter()
            setupFilterMenu()
        } else {
            showSelection()
        }
    }

    private func clearFilters() {
        selectedTime = nil
        selectedAge = nil
        selectedMaterial = nil
        applyAdvancedFilter()
        setupFilterMenu()
    }

    private func showTimeFilter() {
        let alert = UIAlertController(title: "Select Time", message: nil, preferredStyle: .actionSheet)

        addFilterAction(to: alert, title: "Under 15 min", value: "quick", currentValue: selectedTime) {
            self.selectedTime = $0
        }
        addFilterAction(to: alert, title: "15–30 min", value: "medium", currentValue: selectedTime) {
            self.selectedTime = $0
        }
        addFilterAction(to: alert, title: "30+ min", value: "long", currentValue: selectedTime) {
            self.selectedTime = $0
        }

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    private func showAgeFilter() {
        let alert = UIAlertController(title: "Select Age", message: nil, preferredStyle: .actionSheet)

        addFilterAction(to: alert, title: "3+ yrs", value: "3", currentValue: selectedAge) {
            self.selectedAge = $0
        }
        addFilterAction(to: alert, title: "6+ yrs", value: "6", currentValue: selectedAge) {
            self.selectedAge = $0
        }
        addFilterAction(to: alert, title: "9+ yrs", value: "9", currentValue: selectedAge) {
            self.selectedAge = $0
        }

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    private func showMaterialFilter() {
        let alert = UIAlertController(title: "Materials", message: nil, preferredStyle: .actionSheet)

        addFilterAction(
            to: alert,
            title: "No materials needed",
            value: "no_material",
            currentValue: selectedMaterial
        ) {
            self.selectedMaterial = $0
        }
        addFilterAction(
            to: alert,
            title: "Materials required",
            value: "required",
            currentValue: selectedMaterial
        ) {
            self.selectedMaterial = $0
        }

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    private func addFilterAction(
        to alert: UIAlertController,
        title: String,
        value: String,
        currentValue: String?,
        updateSelection: @escaping (String?) -> Void
    ) {
        alert.addAction(UIAlertAction(title: title, style: .default) { [weak self] _ in
            updateSelection(currentValue == value ? nil : value)
            self?.applyAdvancedFilter()
            self?.setupFilterMenu()
        })
    }

    private func applyAdvancedFilter() {
        filteredActivities = allActivities.filter { activity in
            var matches = true

            if let time = selectedTime {
                matches = matches && activity.timeCategory == time
            }

            if let age = selectedAge, let selected = Int(age) {
                matches = matches && activity.preferredAge >= selected
            }

            if let material = selectedMaterial {
                switch material {
                case "no_material":
                    matches = matches && !activity.needsMaterials
                case "required":
                    matches = matches && activity.needsMaterials
                default:
                    break
                }
            }

            return matches
        }

        if sortByAgeAscending {
            filteredActivities.sort { $0.preferredAge < $1.preferredAge }
        } else {
            filteredActivities.sort { $0.preferredAge > $1.preferredAge }
        }

        collaborativeActivitiesCollectionView.reloadData()
    }

    private func generateCollaborativeLayout() -> UICollectionViewLayout {
        return UICollectionViewCompositionalLayout { _, _ in
            let itemSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .fractionalHeight(1.0)
            )
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            item.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8)

            let groupSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .absolute(310)
            )
            let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitems: [item])

            let section = NSCollectionLayoutSection(group: group)
            section.contentInsets = NSDirectionalEdgeInsets(
                top: 16,
                leading: 12,
                bottom: 20,
                trailing: 12
            )

            return section
        }
    }
}

// MARK: - UICollectionViewDataSource

extension CollaborativeActivitiesListViewController: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return filteredActivities.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "collaborative_list_cell",
            for: indexPath
        ) as! CollaborativeActivityListCell

        let activity = filteredActivities[indexPath.item]
        cell.configureCell(with: activity)

        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension CollaborativeActivitiesListViewController: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let activity = filteredActivities[indexPath.item]
        let vc = CollaborativeActivityStepsViewController()
        vc.activity = activity
        navigationController?.pushViewController(vc, animated: true)
    }
}
