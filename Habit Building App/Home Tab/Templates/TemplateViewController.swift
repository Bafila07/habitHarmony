import UIKit

// MARK: - MODEL
struct TemplateModel {
    let id: String
    let name: String
    let age: String
}

// MARK: - VIEW CONTROLLER
final class TemplateViewController: UIViewController {

    @IBOutlet private weak var collectionView: UICollectionView!

    private var filterButtonRef: UIButton?

    private let allTemplates: [TemplateModel] = [
        TemplateModel(id: "template0", name: "Rainbow Adventure", age: "3+ yrs"),
        TemplateModel(id: "template1", name: "Park Fun", age: "3+ yrs"),
        TemplateModel(id: "template2", name: "Sports Arena", age: "6+ yrs"),
        TemplateModel(id: "template3", name: "Colorful Dots", age: "3+ yrs"),
        TemplateModel(id: "template4", name: "Confetti Frame", age: "5+ yrs"),
        TemplateModel(id: "template5", name: "Cute Bunnies", age: "3+ yrs"),
        TemplateModel(id: "template6", name: "Party Dots", age: "3+ yrs"),
        TemplateModel(id: "template7", name: "Strawberry Garden", age: "3+ yrs"),
        TemplateModel(id: "template8", name: "Soft Pastels", age: "3+ yrs"),
        TemplateModel(id: "template9", name: "Sunny Kids", age: "3+ yrs"),
        TemplateModel(id: "template10", name: "Sports Mix", age: "6+ yrs"),
        TemplateModel(id: "template11", name: "Play Blocks", age: "3+ yrs"),
        TemplateModel(id: "template12", name: "Colorful Hands", age: "3+ yrs"),
        TemplateModel(id: "template13", name: "Park Friends", age: "5+ yrs"),
        TemplateModel(id: "template14", name: "Bunny Love", age: "3+ yrs"),
        TemplateModel(id: "template15", name: "Jungle Pals", age: "6+ yrs"),
        TemplateModel(id: "template16", name: "Space Explorer", age: "6+ yrs"),
        TemplateModel(id: "template17", name: "Kids Party", age: "3+ yrs"),
        TemplateModel(id: "template18", name: "Galaxy Fun", age: "8+ yrs"),
        TemplateModel(id: "template19", name: "Star Border", age: "5+ yrs"),
        TemplateModel(id: "template20", name: "Playground Joy", age: "3+ yrs"),
        TemplateModel(id: "template21", name: "Sweet Treats", age: "5+ yrs"),
        TemplateModel(id: "template22", name: "Space Adventure", age: "6+ yrs"),
        TemplateModel(id: "template23", name: "Nature Calm", age: "5+ yrs"),
        TemplateModel(id: "template24", name: "Cosmic Stars", age: "8+ yrs"),
        TemplateModel(id: "template25", name: "ABC Fun", age: "3+ yrs")
    ]

    private var filteredTemplates: [TemplateModel] = []
    private var currentAgeFilter: String? = nil
    private let weeklyHabitCapacity = 6
    private let monthlyHabitCapacity = 3

    // MARK: - LIFECYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppTheme.background
        filteredTemplates = allTemplates
        setupNavigationBar()
        setupCollectionView()
    }

    // MARK: - HEADER UI
    private func setupNavigationBar() {

        navigationController?.setNavigationBarHidden(true, animated: false)

        let headerContainer = UIView()
        headerContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headerContainer)

        // TITLE
        let titleLabel = UILabel()
        titleLabel.text = "Templates"
        titleLabel.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        titleLabel.textColor = AppTheme.darkGreen
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        // SUBTITLE
        let subtitleLabel = UILabel()
        subtitleLabel.text = "Choose a template to create your habit chart"
        subtitleLabel.font = UIFont.systemFont(ofSize: 15, weight: .regular)
        subtitleLabel.textColor = AppTheme.mutedText
        subtitleLabel.alpha = 0.8
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 2
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false

        // FILTER BUTTON
        let filterButton = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 16, weight: .medium)
        let image = UIImage(systemName: "line.3.horizontal.decrease.circle", withConfiguration: config)

        filterButton.setImage(image, for: .normal)
        filterButton.tintColor = AppTheme.darkGreen
        filterButton.backgroundColor = AppTheme.cardBackground
        filterButton.layer.cornerRadius = 18
        filterButton.layer.shadowColor = UIColor.black.cgColor
        filterButton.layer.shadowOpacity = 0.06
        filterButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        filterButton.layer.shadowRadius = 10
        filterButton.translatesAutoresizingMaskIntoConstraints = false
        filterButton.addTarget(self, action: #selector(filterTapped(_:)), for: .touchUpInside)

        self.filterButtonRef = filterButton

        headerContainer.addSubview(titleLabel)
        headerContainer.addSubview(subtitleLabel)
        headerContainer.addSubview(filterButton)

        // MOVE COLLECTION VIEW
        collectionView.removeFromSuperview()
        view.addSubview(collectionView)
        collectionView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            headerContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            titleLabel.topAnchor.constraint(equalTo: headerContainer.topAnchor, constant: 20),
            titleLabel.centerXAnchor.constraint(equalTo: headerContainer.centerXAnchor),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            subtitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            subtitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            subtitleLabel.bottomAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: -16),

            filterButton.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            filterButton.trailingAnchor.constraint(equalTo: headerContainer.trailingAnchor, constant: -20),
            filterButton.widthAnchor.constraint(equalToConstant: 36),
            filterButton.heightAnchor.constraint(equalToConstant: 36),

            collectionView.topAnchor.constraint(equalTo: headerContainer.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    // MARK: - COLLECTION SETUP
    private func setupCollectionView() {
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.backgroundColor = AppTheme.background
        collectionView.register(TemplatePreviewCell.self, forCellWithReuseIdentifier: "TemplatePreviewCell")
    }

    // MARK: - FILTER ACTION
    @objc private func filterTapped(_ sender: UIButton) {

        let alert = UIAlertController(title: "Filter by Age", message: nil, preferredStyle: .actionSheet)

        let ages = Array(Set(allTemplates.map { $0.age })).sorted()

        alert.addAction(UIAlertAction(title: "All Ages", style: .default) { [weak self] _ in
            self?.applyFilter(age: nil)
        })

        for age in ages {
            alert.addAction(UIAlertAction(title: age, style: .default) { [weak self] _ in
                self?.applyFilter(age: age)
            })
        }

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        if let popover = alert.popoverPresentationController {
            popover.sourceView = sender
            popover.sourceRect = sender.bounds
            popover.permittedArrowDirections = .up
        }

        present(alert, animated: true)
    }

    private func applyFilter(age: String?) {
        currentAgeFilter = age

        if let age = age {
            filteredTemplates = allTemplates.filter { $0.age == age }
        } else {
            filteredTemplates = allTemplates
        }

        collectionView.reloadData()
    }
}

// MARK: - DATASOURCE
extension TemplateViewController: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return filteredTemplates.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "TemplatePreviewCell",
            for: indexPath
        ) as! TemplatePreviewCell

        let template = filteredTemplates[indexPath.item]
        cell.configure(
            template: UIImage(named: template.id),
            name: template.name,
            age: template.age
        )

        return cell
    }
}

// MARK: - DELEGATE
extension TemplateViewController: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {

        let templateModel = filteredTemplates[indexPath.item]

        guard let templateImage = UIImage(named: templateModel.id) else { return }
        
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let vc = storyboard.instantiateViewController(withIdentifier: "PreviewViewController") as? PreviewViewController {
            vc.pageCountProvider = { [weak self] isWeekly in
                guard let self else { return 1 }
                return self.pageCount(for: self.assignedHabitsForTemplate(), isWeekly: isWeekly)
            }

            vc.imageGenerator = { [weak self] isWeekly, pageIndex in
                guard let self else { return UIImage() }

                let assignedHabits = self.assignedHabitsForTemplate()
                let safePageIndex = self.safePageIndex(pageIndex, habitCount: assignedHabits.count, isWeekly: isWeekly)
                let habitsToDraw = self.templateHabits(from: assignedHabits, pageIndex: safePageIndex, isWeekly: isWeekly)

                return self.generateImage(
                    template: templateImage,
                    habits: habitsToDraw,
                    isWeekly: isWeekly,
                    pageIndex: safePageIndex
                )
            }
            vc.previewImage = vc.imageGenerator?(true, 0)
            navigationController?.pushViewController(vc, animated: true)
        }
    }

    private func assignedHabitsForTemplate() -> [Habit] {
        let calendar = Calendar.current

        return HabitDataModel.shared.getUserAddedHabits()
            .filter { !$0.assignedDates.isEmpty }
            .sorted { lhs, rhs in
                let lhsStart = lhs.assignedDates.map { calendar.startOfDay(for: $0) }.min() ?? .distantFuture
                let rhsStart = rhs.assignedDates.map { calendar.startOfDay(for: $0) }.min() ?? .distantFuture

                if lhsStart != rhsStart {
                    return lhsStart < rhsStart
                }

                return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
            }
    }

    private func habitCapacity(isWeekly: Bool) -> Int {
        isWeekly ? weeklyHabitCapacity : monthlyHabitCapacity
    }

    private func pageCount(for habits: [Habit], isWeekly: Bool) -> Int {
        let capacity = habitCapacity(isWeekly: isWeekly)
        guard !habits.isEmpty, capacity > 0 else { return 1 }
        return Int(ceil(Double(habits.count) / Double(capacity)))
    }

    private func safePageIndex(_ pageIndex: Int, habitCount: Int, isWeekly: Bool) -> Int {
        let maxPage = max(Int(ceil(Double(habitCount) / Double(habitCapacity(isWeekly: isWeekly)))) - 1, 0)
        return min(max(pageIndex, 0), maxPage)
    }

    private func templateHabits(from habits: [Habit], pageIndex: Int, isWeekly: Bool) -> [Habit] {
        let capacity = habitCapacity(isWeekly: isWeekly)
        let startIndex = pageIndex * capacity
        guard startIndex < habits.count else { return [] }
        return Array(habits.dropFirst(startIndex).prefix(capacity))
    }

    private func generateImage(template: UIImage, habits: [Habit], isWeekly: Bool, pageIndex: Int) -> UIImage {
        let size = CGSize(width: 595, height: 842)
        let renderer = UIGraphicsImageRenderer(size: size)

        return renderer.image { _ in
            template.draw(in: CGRect(origin: .zero, size: size))
            drawTitle(in: size)
            if habits.isEmpty {
                drawNoHabitsMessage(in: size)
            } else {
                let startNumber = pageIndex * habitCapacity(isWeekly: isWeekly) + 1
                drawHabits(habits, in: size, isWeekly: isWeekly, startNumber: startNumber)
            }
        }
    }

    private func drawTitle(in size: CGSize) {
        let margin: CGFloat = 78
        let childName = UserDefaults.standard.string(forKey: "childName")?.trimmingCharacters(
            in: .whitespacesAndNewlines
        ) ?? ""
        let parentGender = (UserDefaults.standard.string(forKey: "parentGender") ?? "male").lowercased()

        let parentTitle: String
        switch parentGender {
        case "male": parentTitle = "papa"
        case "female": parentTitle = "mumma"
        default: parentTitle = "parent"
        }

        let headline = childName.isEmpty ? "Habits for Kittu" : "Habits for \(childName)" // fallback for preview
        let subtitle = "Created by \(parentTitle)"

        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center

        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 34),
            .foregroundColor: UIColor.black,
            .paragraphStyle: paragraphStyle
        ]

        let subtitleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 15, weight: .medium),
            .foregroundColor: UIColor.darkGray,
            .paragraphStyle: paragraphStyle
        ]

        headline.draw(
            in: CGRect(x: margin, y: 80, width: size.width - 2 * margin, height: 42),
            withAttributes: titleAttributes
        )

        subtitle.draw(
            in: CGRect(x: margin, y: 125, width: size.width - 2 * margin, height: 22),
            withAttributes: subtitleAttributes
        )
    }

    private func drawHabits(_ habits: [Habit], in size: CGSize, isWeekly: Bool, startNumber: Int) {
        let textAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 22, weight: .semibold),
            .foregroundColor: UIColor.black
        ]

        let margin: CGFloat = 110
        let titleWidth = size.width - (margin * 2)
        var y: CGFloat = 160

        for (index, habit) in habits.enumerated() {
            let textX = margin
            let text = "\(startNumber + index). \(habit.title)"

            (text as NSString).draw(
                with: CGRect(x: textX, y: y, width: titleWidth, height: 56),
                options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine],
                attributes: textAttributes,
                context: nil
            )
            y += 38

            if isWeekly {
                let boxSize: CGFloat = 28
                let spacing: CGFloat = 8
                let days = ["S", "M", "T", "W", "T", "F", "S"]
                for (i, day) in days.enumerated() {
                    let x = textX + CGFloat(i) * (boxSize + spacing)
                    let rect = CGRect(x: x, y: y, width: boxSize, height: boxSize)
                    drawBox(rect: rect, text: day)
                }
                y += boxSize + 24
            } else {
                let boxSize: CGFloat = 28
                let spacing: CGFloat = 6
                let boxesPerRow = 10
                for i in 0..<31 {
                    let row = i / boxesPerRow
                    let col = i % boxesPerRow
                    let x = textX + CGFloat(col) * (boxSize + spacing)
                    let rowY = y + CGFloat(row) * (boxSize + spacing)
                    let rect = CGRect(x: x, y: rowY, width: boxSize, height: boxSize)
                    drawBox(rect: rect, text: "\(i + 1)", fontSize: 13)
                }
                y += (boxSize * 4 + spacing * 3) + 24
            }

            if y > size.height - 100 {
                break
            }
        }
    }

    private func drawNoHabitsMessage(in size: CGSize) {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center

        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 30, weight: .bold),
            .foregroundColor: UIColor.black,
            .paragraphStyle: paragraphStyle
        ]

        let subtitleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 16, weight: .medium),
            .foregroundColor: UIColor.darkGray,
            .paragraphStyle: paragraphStyle
        ]

        "No habits added".draw(
            in: CGRect(x: 70, y: 350, width: size.width - 140, height: 42),
            withAttributes: titleAttributes
        )

        "Add and schedule habits to fill this chart.".draw(
            in: CGRect(x: 70, y: 396, width: size.width - 140, height: 48),
            withAttributes: subtitleAttributes
        )
    }
    
    private func drawBox(rect: CGRect, text: String, fontSize: CGFloat = 13) {
        let path = UIBezierPath(roundedRect: rect, cornerRadius: 4)
        UIColor.black.setStroke()
        path.lineWidth = 1.0
        path.stroke()

        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center

        let dayAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: fontSize, weight: .regular),
            .foregroundColor: UIColor.darkGray,
            .paragraphStyle: paragraphStyle
        ]

        let textSize = text.size(withAttributes: dayAttributes)
        let textRect = CGRect(x: rect.origin.x, y: rect.origin.y + (rect.height - textSize.height) / 2, width: rect.width, height: textSize.height)
        text.draw(in: textRect, withAttributes: dayAttributes)
    }
}

// MARK: - LAYOUT
extension TemplateViewController: UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {

        let padding: CGFloat = 16
        let totalSpacing = padding * 3
        let width = (collectionView.frame.width - totalSpacing) / 2

        let height = (width * 1.3) + 60
        return CGSize(width: width, height: height)
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 16
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 20
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {

        return UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
    }
}
