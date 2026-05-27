import UIKit

final class CollaborativeActivitiesListViewController: UIViewController {

    @IBOutlet private weak var collaborativeActivitiesCollectionView: UICollectionView!

    private weak var parentStackView: UIStackView?
    private var allActivities: [CollaborativeActivityList] = []
    private var customActivities: [CollaborativeActivityList] = []
    private var filteredActivities: [CollaborativeActivityList] = []
    private var selectedActivity: CollaborativeActivityList?
    
    private var lastDeletedActivity: (activity: CollaborativeActivityList, index: Int)?
    private var undoTimer: Timer?
    private let undoView = UIView()

    private var selectedTime: String?
    private var selectedAge: String?
    private var selectedMaterial: String?
    private var sortByAgeAscending = true
    
    private var isShowingCustom = false
    
    private let toggleContainer: UIView = {
        let v = UIView()
        v.backgroundColor = AppTheme.cardBackground
        v.layer.cornerRadius = 20
        v.layer.borderWidth = 1
        v.layer.borderColor = AppTheme.cardBorder.cgColor
        v.layer.shadowColor = UIColor.black.cgColor
        v.layer.shadowOpacity = 0.06
        v.layer.shadowOffset = CGSize(width: 0, height: 4)
        v.layer.shadowRadius = 10
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    
    private let defaultButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Curated", for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 15, weight: .bold)
        b.layer.cornerRadius = 17
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()
    
    private let customButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Custom", for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 15, weight: .bold)
        b.layer.cornerRadius = 17
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private let filterButton: UIButton = {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .bold)
        button.setImage(UIImage(systemName: "line.3.horizontal.decrease.circle", withConfiguration: config), for: .normal)
        button.tintColor = AppTheme.darkGreen
        button.backgroundColor = AppTheme.cardBackground
        button.layer.cornerRadius = 23
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = 0.06
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 12
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let emptyStateView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.isHidden = true
        return v
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = AppTheme.background
        collaborativeActivitiesCollectionView.backgroundColor = .clear
        collaborativeActivitiesCollectionView.showsVerticalScrollIndicator = false
        
        setupData()
        setupCollectionView()
        setupHeaderAndEmptyState()
        setupFilterMenu()
        setupUndoView()
        updateToggleUI()
        NotificationCenter.default.addObserver(self, selector: #selector(handleProgressChange), name: .collaborativeActivityProgressDidChange, object: nil)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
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
        
    private func setupHeaderAndEmptyState() {
        guard let stackView = collaborativeActivitiesCollectionView.superview as? UIStackView else { return }
        parentStackView = stackView

        view.constraints.forEach { constraint in
            if (constraint.firstItem as? UIStackView) === stackView && constraint.firstAttribute == .top {
                constraint.constant = 26
            }
            if (constraint.firstItem as? UIStackView) === stackView && constraint.firstAttribute == .leading {
                constraint.constant = 16
            }
            if (constraint.secondItem as? UIStackView) === stackView && constraint.firstAttribute == .trailing {
                constraint.constant = 16
            }
        }
        stackView.spacing = 18
        collaborativeActivitiesCollectionView.contentInset = UIEdgeInsets(top: 2, left: 0, bottom: 28, right: 0)

        for arrangedSubview in stackView.arrangedSubviews where arrangedSubview !== collaborativeActivitiesCollectionView {
            stackView.removeArrangedSubview(arrangedSubview)
            arrangedSubview.removeFromSuperview()
        }

        let topControlsView = UIView()
        topControlsView.translatesAutoresizingMaskIntoConstraints = false

        let titleWrapper = UIView()
        titleWrapper.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = UILabel()
        titleLabel.text = "Collaborative Activities"
        titleLabel.font = .systemFont(ofSize: 29, weight: .heavy)
        titleLabel.textColor = AppTheme.darkGreen
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.82
        titleLabel.numberOfLines = 1
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleWrapper.addSubview(titleLabel)

        toggleContainer.addSubview(defaultButton)
        toggleContainer.addSubview(customButton)
        topControlsView.addSubview(toggleContainer)
        topControlsView.addSubview(filterButton)
        
        defaultButton.addTarget(self, action: #selector(toggleTapped(_:)), for: .touchUpInside)
        customButton.addTarget(self, action: #selector(toggleTapped(_:)), for: .touchUpInside)
        filterButton.addTarget(self, action: #selector(filterButtonTapped), for: .touchUpInside)
        
        stackView.insertArrangedSubview(topControlsView, at: 0)
        stackView.setCustomSpacing(14, after: topControlsView)
        stackView.insertArrangedSubview(titleWrapper, at: 1)
        stackView.setCustomSpacing(12, after: titleWrapper)
        stackView.insertArrangedSubview(emptyStateView, at: 2)
        
        let emptyImageView = UIImageView(image: UIImage(systemName: "list.clipboard.fill"))
        emptyImageView.contentMode = .scaleAspectFit
        emptyImageView.tintColor = AppTheme.primaryGreen.withAlphaComponent(0.6)
        emptyImageView.translatesAutoresizingMaskIntoConstraints = false
        
        let emptyTitle = UILabel()
        emptyTitle.text = "Your Custom Activities"
        emptyTitle.font = .systemFont(ofSize: 20, weight: .bold)
        emptyTitle.textColor = AppTheme.darkGreen
        emptyTitle.textAlignment = .center
        emptyTitle.translatesAutoresizingMaskIntoConstraints = false
        
        let emptySubtitle = UILabel()
        emptySubtitle.text = "Add activities that matter to your family\nand build your own collection."
        emptySubtitle.font = .systemFont(ofSize: 14, weight: .regular)
        emptySubtitle.textColor = .secondaryLabel
        emptySubtitle.textAlignment = .center
        emptySubtitle.numberOfLines = 0
        emptySubtitle.translatesAutoresizingMaskIntoConstraints = false
        
        let addIconContainer = UIView()
        addIconContainer.backgroundColor = AppTheme.darkGreen
        addIconContainer.layer.cornerRadius = 20
        addIconContainer.translatesAutoresizingMaskIntoConstraints = false
        
        let addIcon = UIImageView(image: UIImage(systemName: "plus"))
        addIcon.tintColor = .white
        addIcon.translatesAutoresizingMaskIntoConstraints = false
        addIconContainer.addSubview(addIcon)
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(addCustomActivity))
        addIconContainer.addGestureRecognizer(tap)
        addIconContainer.isUserInteractionEnabled = true
        
        emptyStateView.addSubview(emptyImageView)
        emptyStateView.addSubview(addIconContainer)
        emptyStateView.addSubview(emptyTitle)
        emptyStateView.addSubview(emptySubtitle)
        
        NSLayoutConstraint.activate([
            topControlsView.heightAnchor.constraint(equalToConstant: 54),

            toggleContainer.centerXAnchor.constraint(equalTo: topControlsView.centerXAnchor),
            toggleContainer.centerYAnchor.constraint(equalTo: topControlsView.centerYAnchor),
            toggleContainer.heightAnchor.constraint(equalToConstant: 40),
            toggleContainer.widthAnchor.constraint(equalToConstant: 220),

            filterButton.centerYAnchor.constraint(equalTo: toggleContainer.centerYAnchor),
            filterButton.trailingAnchor.constraint(equalTo: topControlsView.trailingAnchor, constant: -8),
            filterButton.widthAnchor.constraint(equalToConstant: 46),
            filterButton.heightAnchor.constraint(equalToConstant: 46),
            
            defaultButton.leadingAnchor.constraint(equalTo: toggleContainer.leadingAnchor, constant: 4),
            defaultButton.topAnchor.constraint(equalTo: toggleContainer.topAnchor, constant: 4),
            defaultButton.bottomAnchor.constraint(equalTo: toggleContainer.bottomAnchor, constant: -4),
            defaultButton.widthAnchor.constraint(equalTo: toggleContainer.widthAnchor, multiplier: 0.5, constant: -4),
            
            customButton.trailingAnchor.constraint(equalTo: toggleContainer.trailingAnchor, constant: -4),
            customButton.topAnchor.constraint(equalTo: toggleContainer.topAnchor, constant: 4),
            customButton.bottomAnchor.constraint(equalTo: toggleContainer.bottomAnchor, constant: -4),
            customButton.widthAnchor.constraint(equalTo: toggleContainer.widthAnchor, multiplier: 0.5, constant: -4),

            titleWrapper.heightAnchor.constraint(equalToConstant: 46),
            titleLabel.leadingAnchor.constraint(equalTo: titleWrapper.leadingAnchor, constant: 2),
            titleLabel.centerYAnchor.constraint(equalTo: titleWrapper.centerYAnchor),
            titleLabel.widthAnchor.constraint(lessThanOrEqualTo: titleWrapper.widthAnchor, constant: -20),
            titleLabel.heightAnchor.constraint(equalToConstant: 42),
            
            emptyImageView.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            emptyImageView.centerYAnchor.constraint(equalTo: emptyStateView.centerYAnchor, constant: -60),
            emptyImageView.widthAnchor.constraint(equalToConstant: 100),
            emptyImageView.heightAnchor.constraint(equalToConstant: 120),
            
            addIconContainer.trailingAnchor.constraint(equalTo: emptyImageView.trailingAnchor, constant: 15),
            addIconContainer.bottomAnchor.constraint(equalTo: emptyImageView.bottomAnchor, constant: 5),
            addIconContainer.widthAnchor.constraint(equalToConstant: 40),
            addIconContainer.heightAnchor.constraint(equalToConstant: 40),
            
            addIcon.centerXAnchor.constraint(equalTo: addIconContainer.centerXAnchor),
            addIcon.centerYAnchor.constraint(equalTo: addIconContainer.centerYAnchor),
            addIcon.widthAnchor.constraint(equalToConstant: 20),
            addIcon.heightAnchor.constraint(equalToConstant: 20),
            
            emptyTitle.topAnchor.constraint(equalTo: emptyImageView.bottomAnchor, constant: 24),
            emptyTitle.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            emptyTitle.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            
            emptySubtitle.topAnchor.constraint(equalTo: emptyTitle.bottomAnchor, constant: 8),
            emptySubtitle.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor, constant: 20),
            emptySubtitle.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor, constant: -20)
        ])
    }
    
    private func setupUndoView() {
        undoView.backgroundColor = UIColor(white: 0.1, alpha: 0.9)
        undoView.layer.cornerRadius = 12
        undoView.translatesAutoresizingMaskIntoConstraints = false
        undoView.isHidden = true
        view.addSubview(undoView)
        
        let label = UILabel()
        label.text = "Activity deleted"
        label.textColor = .white
        label.font = .systemFont(ofSize: 14)
        label.translatesAutoresizingMaskIntoConstraints = false
        
        let undoBtn = UIButton(type: .system)
        undoBtn.setTitle("Undo", for: .normal)
        undoBtn.setTitleColor(AppTheme.primaryGreen, for: .normal)
        undoBtn.titleLabel?.font = .systemFont(ofSize: 14, weight: .bold)
        undoBtn.addTarget(self, action: #selector(undoDelete), for: .touchUpInside)
        undoBtn.translatesAutoresizingMaskIntoConstraints = false
        
        undoView.addSubview(label)
        undoView.addSubview(undoBtn)
        
        NSLayoutConstraint.activate([
            undoView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -100),
            undoView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            undoView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            undoView.heightAnchor.constraint(equalToConstant: 50),
            
            label.leadingAnchor.constraint(equalTo: undoView.leadingAnchor, constant: 16),
            label.centerYAnchor.constraint(equalTo: undoView.centerYAnchor),
            
            undoBtn.trailingAnchor.constraint(equalTo: undoView.trailingAnchor, constant: -16),
            undoBtn.centerYAnchor.constraint(equalTo: undoView.centerYAnchor)
        ])
    }
    
    @objc private func undoDelete() {
        guard let last = lastDeletedActivity else { return }
        customActivities.insert(last.activity, at: last.index)
        lastDeletedActivity = nil
        hideUndoView()
        updateToggleUI()
    }
    
    private func showUndoView() {
        undoView.isHidden = false
        undoView.alpha = 0
        UIView.animate(withDuration: 0.3) {
            self.undoView.alpha = 1
        }
        undoTimer?.invalidate()
        undoTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: false) { [weak self] _ in
            self?.hideUndoView()
        }
    }
    
    private func hideUndoView() {
        UIView.animate(withDuration: 0.3, animations: {
            self.undoView.alpha = 0
        }) { _ in
            self.undoView.isHidden = true
        }
    }

    @objc private func toggleTapped(_ sender: UIButton) {
        isShowingCustom = (sender == customButton)
        updateToggleUI()
    }
    
    private func updateToggleUI() {
        let activeColor = AppTheme.darkGreen
        let inactiveColor = UIColor.clear
        
        let activeTextColor = UIColor.white
        let inactiveTextColor = AppTheme.darkGreen.withAlphaComponent(0.7)
        
        if isShowingCustom {
            customButton.backgroundColor = activeColor
            customButton.setTitleColor(activeTextColor, for: .normal)
            customButton.tintColor = activeTextColor
            
            defaultButton.backgroundColor = inactiveColor
            defaultButton.setTitleColor(inactiveTextColor, for: .normal)
            defaultButton.tintColor = inactiveTextColor
            
            if customActivities.isEmpty {
                collaborativeActivitiesCollectionView.isHidden = true
                emptyStateView.isHidden = false
                parentStackView?.setCustomSpacing(0, after: emptyStateView)
            } else {
                collaborativeActivitiesCollectionView.isHidden = false
                emptyStateView.isHidden = true
            }
            
            setupFilterMenu()
            
        } else {
            defaultButton.backgroundColor = activeColor
            defaultButton.setTitleColor(activeTextColor, for: .normal)
            defaultButton.tintColor = activeTextColor
            
            customButton.backgroundColor = inactiveColor
            customButton.setTitleColor(inactiveTextColor, for: .normal)
            customButton.tintColor = inactiveTextColor
            
            collaborativeActivitiesCollectionView.isHidden = false
            emptyStateView.isHidden = true
            
            setupFilterMenu()
        }
        applyAdvancedFilter()
    }

    @objc private func filterButtonTapped() {
        guard !isShowingCustom else {
            addCustomActivity()
            return
        }
        filterButton.showsMenuAsPrimaryAction = true
        filterButton.menu = filterMenu()
    }

    @objc private func addCustomActivity() {
        let vc = AddCustomActivityViewController()
        vc.delegate = self
        vc.modalPresentationStyle = .formSheet
        if let sheet = vc.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = true
        }
        present(vc, animated: true)
    }

    private func setupFilterMenu() {
        filterButton.menu = isShowingCustom ? nil : filterMenu()
        filterButton.showsMenuAsPrimaryAction = !isShowingCustom
        let plusConfig = UIImage.SymbolConfiguration(pointSize: 20, weight: .bold)
        filterButton.setImage(
            UIImage(systemName: isShowingCustom ? "plus" : "line.3.horizontal.decrease.circle", withConfiguration: plusConfig),
            for: .normal
        )

        if isShowingCustom {
            navigationItem.rightBarButtonItem = UIBarButtonItem(
                image: UIImage(systemName: "plus"),
                style: .plain,
                target: self,
                action: #selector(addCustomActivity)
            )
        } else {
            navigationItem.rightBarButtonItem = UIBarButtonItem(
                image: UIImage(systemName: "line.3.horizontal.decrease.circle"),
                primaryAction: nil,
                menu: filterMenu()
            )
        }
        navigationItem.rightBarButtonItem?.tintColor = AppTheme.darkGreen
    }

    private func filterMenu() -> UIMenu {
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

        return UIMenu(title: "", children: [
            timeMenu,
            ageMenu,
            materialMenu,
            UIMenu(title: "", options: .displayInline, children: [clear])
        ])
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
        let source = isShowingCustom ? customActivities : allActivities
        
        filteredActivities = source.filter { activity in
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
            item.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 4, bottom: 12, trailing: 4)

            let groupSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .absolute(304)
            )
            let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitems: [item])

            let section = NSCollectionLayoutSection(group: group)
            section.contentInsets = NSDirectionalEdgeInsets(
                top: 16,
                leading: 8,
                bottom: 20,
                trailing: 8
            )

            return section
        }
    }
}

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
        cell.configureCell(with: activity, showsStatus: !isShowingCustom)
        
        cell.isDeletable = isShowingCustom
        cell.onDelete = { [weak self] confirm in
            if confirm {
                self?.confirmDelete(at: indexPath)
            } else {
                self?.performDelete(at: indexPath)
            }
        }
        
        return cell
    }
}

extension CollaborativeActivitiesListViewController: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard !isShowingCustom else {
            collectionView.deselectItem(at: indexPath, animated: false)
            return
        }

        let activity = filteredActivities[indexPath.item]
        let vc = CollaborativeActivityStepsViewController()
        vc.activity = activity
        navigationController?.pushViewController(vc, animated: true)
    }
    
    func collectionView(_ collectionView: UICollectionView, contextMenuConfigurationForItemAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        guard isShowingCustom else { return nil }
        
        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { [weak self] _ in
            let delete = UIAction(title: "Delete", image: UIImage(systemName: "trash"), attributes: .destructive) { _ in
                self?.confirmDelete(at: indexPath)
            }
            return UIMenu(title: "", children: [delete])
        }
    }
    
    private func confirmDelete(at indexPath: IndexPath) {
        let alert = UIAlertController(title: "Delete this activity?", message: nil, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            self?.performDelete(at: indexPath)
        })
        present(alert, animated: true)
    }
    
    private func performDelete(at indexPath: IndexPath) {
        guard indexPath.item < filteredActivities.count else { return }
        let activity = filteredActivities[indexPath.item]
        if let index = customActivities.firstIndex(where: { $0.id == activity.id }) {
            lastDeletedActivity = (activity, index)
            customActivities.remove(at: index)
            view.bringSubviewToFront(undoView)
            showUndoView()
            updateToggleUI()
        }
    }
}

extension CollaborativeActivitiesListViewController: AddCustomActivityDelegate {
    func didAddCustomActivity(_ activity: CollaborativeActivityList) {
        customActivities.append(activity)
        updateToggleUI()
    }
}
