import UIKit

final class InlineCalendarTableViewCell: UITableViewCell {

    @IBOutlet private weak var collectionView: UICollectionView!
    @IBOutlet private weak var monthLabel: UILabel!
    @IBOutlet private weak var prevButton: UIButton!
    @IBOutlet private weak var nextButton: UIButton!
    @IBOutlet private weak var prevButtonWidthConstraint: NSLayoutConstraint!
    @IBOutlet private weak var nextButtonWidthConstraint: NSLayoutConstraint!
    @IBOutlet private weak var prevButtonHeightConstraint: NSLayoutConstraint!
    @IBOutlet private weak var nextButtonHeightConstraint: NSLayoutConstraint!

    var onDateSelected: ((Date) -> Void)?

    private let interItemSpacing: CGFloat = 8
    private let horizontalInset: CGFloat = 8

    private var dates: [Date] = []
    private var selectedIndex: Int?
    private var baseDate = Date()
    private var selectedDate = Date()
    private var scheduledDateKeys = Set<String>()
    private var minimumVisibleDate = Calendar.current.startOfDay(for: Date())

    override func awakeFromNib() {
        super.awakeFromNib()
        setupDates()
        setupCollectionView()
        styleContainer()
        styleHeaderButtons()
        updateMonthLabel()

        selectionStyle = .none

        DispatchQueue.main.async {
            self.collectionView.reloadData()
            self.scrollToSelectedDate(animated: false)
        }
    }

    func configure(selectedDate: Date, scheduledDates: [Date] = []) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let normalizedSelectedDate = calendar.startOfDay(for: selectedDate)
        let normalizedScheduledDates = scheduledDates.map { calendar.startOfDay(for: $0) }

        self.selectedDate = normalizedSelectedDate
        scheduledDateKeys = Set(normalizedScheduledDates.map { Habit.dateKey(for: $0) })
        minimumVisibleDate = min(normalizedScheduledDates.min() ?? today, today)
        baseDate = normalizedSelectedDate
        setupDates()
        updateMonthLabel()
        collectionView.reloadData()
        scrollToSelectedDate(animated: false)
    }

    private func setupCollectionView() {
        collectionView.delegate = self
        collectionView.dataSource = self

        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = interItemSpacing
        layout.sectionInset = UIEdgeInsets(
            top: 0,
            left: horizontalInset,
            bottom: 0,
            right: horizontalInset
        )

        collectionView.collectionViewLayout = layout
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.backgroundColor = .clear
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.register(
            UINib(nibName: "DateCollectionViewCell", bundle: nil),
            forCellWithReuseIdentifier: "DateCollectionViewCell"
        )
    }

    private func setupDates() {
        let calendar = Calendar.current

        guard let monthRange = calendar.dateInterval(of: .month, for: baseDate) else {
            return
        }

        var generatedDates: [Date] = []
        let startDate = max(monthRange.start, minimumVisibleDate)
        guard startDate < monthRange.end else {
            dates = []
            selectedIndex = nil
            return
        }

        var currentDate = startDate

        while currentDate < monthRange.end {
            generatedDates.append(currentDate)

            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else {
                break
            }
            currentDate = nextDate
        }

        dates = generatedDates

        if calendar.isDate(selectedDate, equalTo: baseDate, toGranularity: .month) {
            selectedIndex = dates.firstIndex {
                calendar.isDate($0, inSameDayAs: selectedDate)
            }
        } else {
            selectedIndex = nil
        }
    }

    private func updateMonthLabel() {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"

        monthLabel.text = formatter.string(from: baseDate)
        monthLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        monthLabel.textColor = AppTheme.darkGreen
        updateNavigationButtons()
    }

    private func styleContainer() {
        backgroundColor = .clear
        contentView.backgroundColor = AppTheme.softGreenBackground
        contentView.layer.cornerRadius = 28
        contentView.layer.masksToBounds = true
        layer.shadowColor = UIColor.clear.cgColor
    }

    private func styleHeaderButtons() {
        [prevButton, nextButton].forEach { button in
            guard let button else {
                return
            }

            button.backgroundColor = AppTheme.cardBackground
            button.layer.cornerRadius = 15
            button.layer.masksToBounds = false
            button.layer.shadowColor = UIColor.black.withAlphaComponent(0.06).cgColor
            button.layer.shadowOpacity = 1
            button.layer.shadowRadius = 6
            button.layer.shadowOffset = CGSize(width: 0, height: 2)
            button.layer.borderWidth = 1
            button.layer.borderColor = UIColor(
                red: 0.94,
                green: 0.94,
                blue: 0.97,
                alpha: 1.0
            ).cgColor
            button.tintColor = AppTheme.darkGreen
            button.setPreferredSymbolConfiguration(
                UIImage.SymbolConfiguration(pointSize: 12, weight: .bold),
                forImageIn: .normal
            )
            var configuration = button.configuration ?? .plain()
            configuration.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 6, bottom: 6, trailing: 6)
            button.configuration = configuration
        }

        prevButtonWidthConstraint.constant = 30
        nextButtonWidthConstraint.constant = 30
        prevButtonHeightConstraint.constant = 30
        nextButtonHeightConstraint.constant = 30

        prevButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        nextButton.setImage(UIImage(systemName: "chevron.right"), for: .normal)
    }

    @IBAction private func prevMonthTapped(_ sender: UIButton) {
        guard prevButton.isEnabled else { return }
        guard let newDate = Calendar.current.date(byAdding: .month, value: -1, to: baseDate) else {
            return
        }

        baseDate = newDate
        setupDates()
        updateMonthLabel()
        collectionView.reloadData()
        scrollToSelectedDate(animated: true)
    }

    @IBAction private func nextMonthTapped(_ sender: UIButton) {
        guard let newDate = Calendar.current.date(byAdding: .month, value: 1, to: baseDate) else {
            return
        }

        baseDate = newDate
        setupDates()
        updateMonthLabel()
        collectionView.reloadData()
        scrollToSelectedDate(animated: true)
    }

    private func scrollToSelectedDate(animated: Bool) {
        guard let selectedIndex else {
            return
        }

        let indexPath = IndexPath(item: selectedIndex, section: 0)
        collectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: animated)
    }

    private func updateNavigationButtons() {
        let calendar = Calendar.current
        let previousMonth = calendar.date(byAdding: .month, value: -1, to: baseDate)
        let previousMonthRange = previousMonth.flatMap { calendar.dateInterval(of: .month, for: $0) }
        let canMoveBackward = previousMonthRange.map { $0.end > minimumVisibleDate } ?? false

        prevButton.isEnabled = canMoveBackward
        prevButton.alpha = canMoveBackward ? 1.0 : 0.42
        nextButton.isEnabled = true
        nextButton.alpha = 1.0
    }
}

// MARK: - UICollectionViewDataSource

extension InlineCalendarTableViewCell: UICollectionViewDataSource {

    func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        return dates.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "DateCollectionViewCell",
            for: indexPath
        ) as! DateCollectionViewCell

        let calendar = Calendar.current
        let date = dates[indexPath.item]
        let normalizedDate = calendar.startOfDay(for: date)
        let today = calendar.startOfDay(for: Date())
        let isScheduled = scheduledDateKeys.contains(Habit.dateKey(for: normalizedDate))
        let isFuture = normalizedDate > today

        let visualState: DateCollectionViewCell.VisualState
        if indexPath.item == selectedIndex {
            visualState = .selected
        } else if isScheduled && isFuture {
            visualState = .upcoming
        } else if isScheduled {
            visualState = .active
        } else if isFuture {
            visualState = .future
        } else {
            visualState = .past
        }

        cell.configure(date: date, state: visualState)
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension InlineCalendarTableViewCell: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let date = Calendar.current.startOfDay(for: dates[indexPath.item])
<<<<<<< HEAD
=======
        let isFuture = date > Calendar.current.startOfDay(for: Date())
        guard !isFuture else { return }
>>>>>>> main

        selectedIndex = indexPath.item
        selectedDate = date

        UIView.performWithoutAnimation {
            collectionView.reloadData()
        }

        scrollToSelectedDate(animated: false)
        onDateSelected?(selectedDate)
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension InlineCalendarTableViewCell: UICollectionViewDelegateFlowLayout {

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let totalSpacing = interItemSpacing * 6
        let availableWidth = collectionView.frame.width - totalSpacing - (horizontalInset * 2)
        let width = availableWidth / 7

        return CGSize(width: floor(width), height: 68)
    }
}
