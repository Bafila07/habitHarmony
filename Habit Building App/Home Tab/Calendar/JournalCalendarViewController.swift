import UIKit

final class JournalCalendarViewController: UIViewController {

    var onDateChanged: ((Date) -> Void)?

    private let calendar = Calendar.current
    private let initialDate: Date
    private var selectedDate: Date
    private var assignedDateKeys = Set<String>()
    private var memoryDateKeys = Set<String>()
    private var selectionBehavior: UICalendarSelectionSingleDate!

    private let calendarView: UICalendarView = {
        let view = UICalendarView()
        view.calendar = Calendar.current
        view.locale = Locale.current
        view.tintColor = AppTheme.darkGreen
        view.backgroundColor = AppTheme.cardBackground
        view.layer.cornerRadius = 22
        view.layer.cornerCurve = .continuous
        view.layer.borderWidth = 1
        view.layer.borderColor = AppTheme.cardBorder.cgColor
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let contentScrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()

    private let contentStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    init(initialDate: Date) {
        let normalizedDate = Calendar.current.startOfDay(for: initialDate)
        self.initialDate = normalizedDate
        self.selectedDate = normalizedDate
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Journal"
        view.backgroundColor = AppTheme.background
        navigationController?.navigationBar.tintColor = AppTheme.darkGreen
        setupCalendar()
        setupContent()
        refreshCalendarMarkers()
        reloadDayContent()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshCalendarMarkers()
        reloadDayContent()
    }

    private func setupCalendar() {
        view.addSubview(calendarView)
        calendarView.delegate = self

        selectionBehavior = UICalendarSelectionSingleDate(delegate: self)
        selectionBehavior.selectedDate = dateComponents(for: initialDate)
        calendarView.selectionBehavior = selectionBehavior
        calendarView.visibleDateComponents = dateComponents(for: initialDate)

        NSLayoutConstraint.activate([
            calendarView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            calendarView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            calendarView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            calendarView.heightAnchor.constraint(equalToConstant: 360)
        ])
    }

    private func setupContent() {
        view.addSubview(contentScrollView)
        contentScrollView.addSubview(contentStackView)

        NSLayoutConstraint.activate([
            contentScrollView.topAnchor.constraint(equalTo: calendarView.bottomAnchor, constant: 14),
            contentScrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            contentScrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            contentScrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStackView.topAnchor.constraint(equalTo: contentScrollView.contentLayoutGuide.topAnchor),
            contentStackView.leadingAnchor.constraint(equalTo: contentScrollView.contentLayoutGuide.leadingAnchor, constant: 16),
            contentStackView.trailingAnchor.constraint(equalTo: contentScrollView.contentLayoutGuide.trailingAnchor, constant: -16),
            contentStackView.bottomAnchor.constraint(equalTo: contentScrollView.contentLayoutGuide.bottomAnchor, constant: -24),
            contentStackView.widthAnchor.constraint(equalTo: contentScrollView.frameLayoutGuide.widthAnchor, constant: -32)
        ])
    }

    private func refreshCalendarMarkers() {
        assignedDateKeys = Set(HabitDataModel.shared.allAssignedDates().map { Habit.dateKey(for: $0) })
        memoryDateKeys = Set(MemoriesManager.shared.fetchMemoryCards().map { Habit.dateKey(for: $0.date) })
        calendarView.reloadDecorations(forDateComponents: monthDateComponents(containing: selectedDate), animated: true)
    }

    private func reloadDayContent() {
        contentStackView.arrangedSubviews.forEach { view in
            contentStackView.removeArrangedSubview(view)
            view.removeFromSuperview()
        }

        let habits = HabitDataModel.shared.getHabits(for: selectedDate)
        let memories = MemoriesManager.shared.fetchMemories(on: selectedDate)

        contentStackView.addArrangedSubview(makeDayHeader(habitsCount: habits.count, memoriesCount: memories.count))

        if !habits.isEmpty {
            contentStackView.addArrangedSubview(makeSectionHeader(title: "Active Habits"))
            habits.forEach { contentStackView.addArrangedSubview(makeHabitCard(for: $0)) }
        }

        if !memories.isEmpty {
            contentStackView.addArrangedSubview(makeSectionHeader(title: "Memories"))
            memories.forEach { contentStackView.addArrangedSubview(makeMemoryCard(for: $0)) }
        }

        if habits.isEmpty && memories.isEmpty {
            contentStackView.addArrangedSubview(makeEmptyState())
        }
    }

    private func makeDayHeader(habitsCount: Int, memoriesCount: Int) -> UIView {
        let container = UIView()
        container.backgroundColor = AppTheme.cardBackground
        container.layer.cornerRadius = 18
        container.layer.cornerCurve = .continuous
        container.layer.borderWidth = 1
        container.layer.borderColor = AppTheme.cardBorder.cgColor
        container.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = UILabel()
        titleLabel.text = dayTitle(for: selectedDate)
        titleLabel.font = UIFont.systemFont(ofSize: 22, weight: .heavy)
        titleLabel.textColor = AppTheme.darkGreen
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let subtitleLabel = UILabel()
        subtitleLabel.text = fullDateText(for: selectedDate)
        subtitleLabel.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        subtitleLabel.textColor = AppTheme.mutedText
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false

        let summaryLabel = UILabel()
        summaryLabel.text = summaryText(habitsCount: habitsCount, memoriesCount: memoriesCount)
        summaryLabel.font = UIFont.systemFont(ofSize: 13, weight: .bold)
        summaryLabel.textColor = AppTheme.darkGreen
        summaryLabel.backgroundColor = AppTheme.primaryGreen.withAlphaComponent(0.14)
        summaryLabel.textAlignment = .center
        summaryLabel.layer.cornerRadius = 11
        summaryLabel.clipsToBounds = true
        summaryLabel.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(titleLabel)
        container.addSubview(subtitleLabel)
        container.addSubview(summaryLabel)

        NSLayoutConstraint.activate([
            container.heightAnchor.constraint(equalToConstant: 92),

            titleLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: summaryLabel.leadingAnchor, constant: -12),
            titleLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 18),

            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 5),

            summaryLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            summaryLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            summaryLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 96),
            summaryLabel.heightAnchor.constraint(equalToConstant: 30)
        ])

        return container
    }

    private func makeSectionHeader(title: String) -> UILabel {
        let label = UILabel()
        label.text = title
        label.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        label.textColor = AppTheme.darkGreen
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }

    private func makeHabitCard(for habit: Habit) -> UIView {
        let card = UIView()
        card.backgroundColor = AppTheme.cardBackground
        card.layer.cornerRadius = 16
        card.layer.cornerCurve = .continuous
        card.layer.borderWidth = 1
        card.layer.borderColor = AppTheme.cardBorder.cgColor
        card.translatesAutoresizingMaskIntoConstraints = false

        let iconBox = UIView()
        iconBox.backgroundColor = AppTheme.softGreenBackground
        iconBox.layer.cornerRadius = 22
        iconBox.translatesAutoresizingMaskIntoConstraints = false

        let iconView = UIImageView(image: UIImage(systemName: habit.icon) ?? UIImage(systemName: "star.fill"))
        iconView.tintColor = statusTint(for: habit.status)
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = UILabel()
        titleLabel.text = habit.title
        titleLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        titleLabel.textColor = AppTheme.darkGreen
        titleLabel.numberOfLines = 2
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let statusLabel = UILabel()
        statusLabel.text = habit.status.displayText
        statusLabel.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        statusLabel.textColor = statusTint(for: habit.status)
        statusLabel.backgroundColor = statusTint(for: habit.status).withAlphaComponent(0.14)
        statusLabel.textAlignment = .center
        statusLabel.layer.cornerRadius = 10
        statusLabel.clipsToBounds = true
        statusLabel.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(iconBox)
        iconBox.addSubview(iconView)
        card.addSubview(titleLabel)
        card.addSubview(statusLabel)

        NSLayoutConstraint.activate([
            card.heightAnchor.constraint(greaterThanOrEqualToConstant: 76),

            iconBox.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            iconBox.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            iconBox.widthAnchor.constraint(equalToConstant: 44),
            iconBox.heightAnchor.constraint(equalToConstant: 44),

            iconView.centerXAnchor.constraint(equalTo: iconBox.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: iconBox.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 22),
            iconView.heightAnchor.constraint(equalToConstant: 22),

            titleLabel.leadingAnchor.constraint(equalTo: iconBox.trailingAnchor, constant: 13),
            titleLabel.trailingAnchor.constraint(equalTo: statusLabel.leadingAnchor, constant: -10),
            titleLabel.centerYAnchor.constraint(equalTo: card.centerYAnchor),

            statusLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            statusLabel.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            statusLabel.widthAnchor.constraint(equalToConstant: 104),
            statusLabel.heightAnchor.constraint(equalToConstant: 24)
        ])

        return card
    }

    private func makeMemoryCard(for memory: MemoryCardDisplay) -> UIControl {
        let card = UIControl()
        card.backgroundColor = AppTheme.cardBackground
        card.layer.cornerRadius = 16
        card.layer.cornerCurve = .continuous
        card.layer.borderWidth = 1
        card.layer.borderColor = AppTheme.cardBorder.cgColor
        card.translatesAutoresizingMaskIntoConstraints = false
        card.addAction(UIAction { [weak self] _ in
            self?.navigationController?.pushViewController(MemoryPreviewViewController(memory: memory), animated: true)
        }, for: .touchUpInside)

        let imageView = UIImageView(image: memory.image)
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 12
        imageView.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = UILabel()
        titleLabel.text = memory.title
        titleLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        titleLabel.textColor = AppTheme.darkGreen
        titleLabel.numberOfLines = 1
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let detailLabel = UILabel()
        detailLabel.text = memory.details.isEmpty ? memory.tag : memory.details
        detailLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        detailLabel.textColor = AppTheme.mutedText
        detailLabel.numberOfLines = 2
        detailLabel.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(imageView)
        card.addSubview(titleLabel)
        card.addSubview(detailLabel)

        NSLayoutConstraint.activate([
            card.heightAnchor.constraint(greaterThanOrEqualToConstant: 88),

            imageView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),
            imageView.topAnchor.constraint(equalTo: card.topAnchor, constant: 12),
            imageView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -12),
            imageView.widthAnchor.constraint(equalToConstant: 64),

            titleLabel.leadingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            titleLabel.topAnchor.constraint(equalTo: imageView.topAnchor, constant: 4),

            detailLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            detailLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            detailLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            detailLabel.bottomAnchor.constraint(lessThanOrEqualTo: card.bottomAnchor, constant: -12)
        ])

        return card
    }

    private func makeEmptyState() -> UIView {
        let container = UIView()
        container.backgroundColor = AppTheme.cardBackground
        container.layer.cornerRadius = 18
        container.layer.cornerCurve = .continuous
        container.layer.borderWidth = 1
        container.layer.borderColor = AppTheme.cardBorder.cgColor
        container.translatesAutoresizingMaskIntoConstraints = false

        let iconView = UIImageView(image: UIImage(systemName: "book.pages"))
        iconView.tintColor = AppTheme.darkGreen
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = UILabel()
        titleLabel.text = "Quiet day"
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = AppTheme.darkGreen
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let subtitleLabel = UILabel()
        subtitleLabel.text = "No habits or memories are saved for this date yet."
        subtitleLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        subtitleLabel.textColor = AppTheme.mutedText
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(iconView)
        container.addSubview(titleLabel)
        container.addSubview(subtitleLabel)

        NSLayoutConstraint.activate([
            container.heightAnchor.constraint(equalToConstant: 156),

            iconView.topAnchor.constraint(equalTo: container.topAnchor, constant: 22),
            iconView.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 34),
            iconView.heightAnchor.constraint(equalToConstant: 34),

            titleLabel.topAnchor.constraint(equalTo: iconView.bottomAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            subtitleLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 28),
            subtitleLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -28)
        ])

        return container
    }

    private func dateComponents(for date: Date) -> DateComponents {
        calendar.dateComponents([.year, .month, .day], from: date)
    }

    private func date(from components: DateComponents?) -> Date? {
        guard let components else { return nil }
        return calendar.date(from: components).map { calendar.startOfDay(for: $0) }
    }

    private func monthDateComponents(containing date: Date) -> [DateComponents] {
        guard let interval = calendar.dateInterval(of: .month, for: date) else {
            return [dateComponents(for: date)]
        }

        var dates: [DateComponents] = []
        var cursor = interval.start
        while cursor < interval.end {
            dates.append(dateComponents(for: cursor))
            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: cursor) else { break }
            cursor = nextDate
        }
        return dates
    }

    private func dayTitle(for date: Date) -> String {
        if calendar.isDateInToday(date) {
            return "Today"
        }

        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter.string(from: date)
    }

    private func fullDateText(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter.string(from: date)
    }

    private func summaryText(habitsCount: Int, memoriesCount: Int) -> String {
        let habitText = habitsCount == 1 ? "1 habit" : "\(habitsCount) habits"
        let memoryText = memoriesCount == 1 ? "1 memory" : "\(memoriesCount) memories"
        return "\(habitText)  •  \(memoryText)"
    }

    private func statusTint(for status: HabitStatus) -> UIColor {
        switch status {
        case .approved:
            return AppTheme.primaryGreen
        case .pendingApproval:
            return AppTheme.warning
        case .rejected:
            return AppTheme.danger
        case .notDone:
            return AppTheme.neutral
        }
    }
}

extension JournalCalendarViewController: UICalendarViewDelegate, UICalendarSelectionSingleDateDelegate {
    func calendarView(_ calendarView: UICalendarView, decorationFor dateComponents: DateComponents) -> UICalendarView.Decoration? {
        guard let date = date(from: dateComponents) else { return nil }

        let key = Habit.dateKey(for: date)
        let hasHabits = assignedDateKeys.contains(key)
        let hasMemories = memoryDateKeys.contains(key)

        switch (hasHabits, hasMemories) {
        case (true, true):
            return .default(color: AppTheme.darkGreen, size: .large)
        case (true, false):
            return .default(color: AppTheme.primaryGreen, size: .medium)
        case (false, true):
            return .default(color: AppTheme.warning, size: .medium)
        case (false, false):
            return nil
        }
    }

    func dateSelection(_ selection: UICalendarSelectionSingleDate, didSelectDate dateComponents: DateComponents?) {
        guard let date = date(from: dateComponents) else { return }
        selectedDate = date
        onDateChanged?(date)
        refreshCalendarMarkers()
        reloadDayContent()
    }
}
