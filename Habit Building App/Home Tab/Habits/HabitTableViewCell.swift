import UIKit

final class HabitTableViewCell: UITableViewCell {

    static let reuseID = "HabitTableViewCell"

    // MARK: - XIB Outlets
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var iconContainerView: UIView!
    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var habitTitleLabel: UILabel!
    @IBOutlet weak var statusLabel: TagPaddingLabel?

    // MARK: - Callbacks
    var onDayStatusChanged: ((Date, HabitStatus) -> Void)?

    // MARK: - State
    private var dayStates: [HabitDayState] = []
    private var checkboxButtons: [UIButton] = []
    private var expandedBottomConstraint: NSLayoutConstraint?
    private var collapsedBottomConstraint: NSLayoutConstraint?
    private var assignedDates: [Date] = []
    private var selectedStatus: HabitStatus = .notDone

    // MARK: - Divider
    private let dividerView: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor.systemGray5
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    // MARK: - Expanded-only section
    private lazy var expandedContentView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.alpha = 0
        v.clipsToBounds = true
        return v
    }()

    // Date row: start | badge | end
    private let startDateLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 11.5, weight: .regular)
        l.textColor = .secondaryLabel
        l.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        return l
    }()

    private let dayBadgeLabel: TagPaddingLabel = {
        let l = TagPaddingLabel()
        l.font = UIFont.systemFont(ofSize: 11.5, weight: .bold)
        l.textAlignment = .center
        l.clipsToBounds = true
        l.layer.cornerRadius = 10
        l.setContentHuggingPriority(.required, for: .horizontal)
        return l
    }()

    private let endDateLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 11.5, weight: .regular)
        l.textColor = .secondaryLabel
        l.textAlignment = .right
        l.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        return l
    }()

    private lazy var dateRowStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [startDateLabel, dayBadgeLabel, endDateLabel])
        stack.axis = .horizontal
        stack.alignment = .center
        stack.distribution = .equalSpacing
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private lazy var weeksStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.alignment = .fill
        stack.distribution = .fill
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        setupBaseUI()
        fixXIBHeaderConstraints()
        setupExpandedContent()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onDayStatusChanged = nil
    }

    // MARK: - Configure

    func configure(with habit: Habit, isExpanded: Bool, dayStates: [HabitDayState]) {
        habitTitleLabel.text = habit.title
        iconImageView.image = UIImage(systemName: habit.icon) ?? UIImage(systemName: "star.fill")

        self.assignedDates = habit.assignedDates.sorted()
        self.dayStates = dayStates
        self.selectedStatus = habit.status
        rebuildWeeklyChecklist()
        updateStatusPill(habit.status)
        populateDateRow(for: habit)
        applyIconTint(for: habit)
        setExpanded(isExpanded, animated: false)
    }

    // MARK: - Base UI

    private func setupBaseUI() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        // Card: white, 16pt radius, subtle shadow.
        cardView.backgroundColor = UIColor(red: 0.97, green: 0.97, blue: 1.0, alpha: 1.0)
        cardView.layer.cornerRadius = 16
        cardView.layer.masksToBounds = false
        contentView.clipsToBounds = false

        cardView.layer.shadowColor = UIColor(red: 0.20, green: 0.18, blue: 0.40, alpha: 1.0).cgColor
        cardView.layer.shadowOffset = CGSize(width: 0, height: 2)
        cardView.layer.shadowRadius = 8
        cardView.layer.shadowOpacity = 0.08

        // Icon container: round circle like the reference.
        iconContainerView.layer.cornerRadius = 20
        iconContainerView.clipsToBounds = true
        iconContainerView.backgroundColor = UIColor(red: 0.93, green: 0.93, blue: 1.0, alpha: 1.0)

        iconImageView.contentMode = .scaleAspectFit

        // Title
        habitTitleLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        habitTitleLabel.textColor = UIColor(red: 0.10, green: 0.08, blue: 0.22, alpha: 1.0)

        // Status pill
        statusLabel?.font = UIFont.systemFont(ofSize: 11, weight: .bold)
        statusLabel?.textAlignment = .center
        statusLabel?.clipsToBounds = true
        statusLabel?.layer.cornerRadius = 10
    }

    // MARK: - Fix XIB centerY drift
    /// The XIB pins both habitTitleLabel and statusLabel to `cardView.centerY`.
    /// When the card grows (expanded), they float to the middle.  
    /// We deactivate those constraints and pin them to iconContainerView.centerY instead.
    private func fixXIBHeaderConstraints() {
        // Collect problem constraints: any that involve title/status label
        // centerY pinned to cardView centerY
        var toDeactivate: [NSLayoutConstraint] = []

        for constraint in cardView.constraints {
            let isTitleOrStatus = constraint.firstItem === habitTitleLabel
                || constraint.secondItem === habitTitleLabel
                || constraint.firstItem === statusLabel
                || constraint.secondItem === statusLabel
            let isCenterY = constraint.firstAttribute == .centerY
                || constraint.secondAttribute == .centerY

            if isTitleOrStatus && isCenterY {
                toDeactivate.append(constraint)
            }
        }

        NSLayoutConstraint.deactivate(toDeactivate)

        // Re-pin both to iconContainerView.centerY
        NSLayoutConstraint.activate([
            habitTitleLabel.centerYAnchor.constraint(equalTo: iconContainerView.centerYAnchor),
            statusLabel!.centerYAnchor.constraint(equalTo: iconContainerView.centerYAnchor)
        ])
    }

    // MARK: - Expanded Content

    private func setupExpandedContent() {
        // Remove the XIB bottom constraint on iconContainerView
        for constraint in cardView.constraints {
            let firstIsIcon = constraint.firstItem === iconContainerView
            let secondIsIcon = constraint.secondItem === iconContainerView
            let isBottom = constraint.firstAttribute == .bottom || constraint.secondAttribute == .bottom
            if isBottom && (firstIsIcon || secondIsIcon) {
                constraint.isActive = false
            }
        }

        // Add divider + expanded section to cardView
        cardView.addSubview(dividerView)
        cardView.addSubview(expandedContentView)
        expandedContentView.addSubview(dateRowStack)
        expandedContentView.addSubview(weeksStackView)

        // Expanded content internal layout
        NSLayoutConstraint.activate([
            dateRowStack.topAnchor.constraint(equalTo: expandedContentView.topAnchor),
            dateRowStack.leadingAnchor.constraint(equalTo: expandedContentView.leadingAnchor),
            dateRowStack.trailingAnchor.constraint(equalTo: expandedContentView.trailingAnchor),

            weeksStackView.topAnchor.constraint(equalTo: dateRowStack.bottomAnchor, constant: 10),
            weeksStackView.leadingAnchor.constraint(equalTo: expandedContentView.leadingAnchor),
            weeksStackView.trailingAnchor.constraint(equalTo: expandedContentView.trailingAnchor),
            weeksStackView.bottomAnchor.constraint(equalTo: expandedContentView.bottomAnchor)
        ])

        // Divider layout: full-width, 1pt, just below the header row
        NSLayoutConstraint.activate([
            dividerView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            dividerView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            dividerView.topAnchor.constraint(equalTo: iconContainerView.bottomAnchor, constant: 12),
            dividerView.heightAnchor.constraint(equalToConstant: 1)
        ])

        // expandedContentView: full width, below divider
        NSLayoutConstraint.activate([
            expandedContentView.topAnchor.constraint(equalTo: dividerView.bottomAnchor, constant: 12),
            expandedContentView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            expandedContentView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16)
        ])

        // Collapsible anchors
        collapsedBottomConstraint = iconContainerView.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -16)
        expandedBottomConstraint  = expandedContentView.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -16)
        collapsedBottomConstraint?.isActive = true
    }

    // MARK: - Date Row Population

    private func populateDateRow(for habit: Habit) {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"

        let sorted = habit.assignedDates.sorted()
        startDateLabel.text = sorted.first.map { formatter.string(from: $0) } ?? "-"
        endDateLabel.text   = sorted.last.map  { formatter.string(from: $0) } ?? "-"

        let checkedCount = dayStates.filter { $0.status == .approved }.count
        let totalCount = max(sorted.count, dayStates.count)
        dayBadgeLabel.text = "Day \(checkedCount) of \(totalCount)"
        styleDayBadge(checked: checkedCount, total: max(totalCount, 1))
    }

    private func styleDayBadge(checked: Int, total: Int) {
        if checked == total {
            dayBadgeLabel.backgroundColor = UIColor(red: 0.20, green: 0.80, blue: 0.40, alpha: 0.14)
            dayBadgeLabel.textColor       = UIColor(red: 0.10, green: 0.58, blue: 0.22, alpha: 1.0)
        } else if checked > 0 {
            dayBadgeLabel.backgroundColor = UIColor(red: 1.00, green: 0.74, blue: 0.18, alpha: 0.18)
            dayBadgeLabel.textColor       = UIColor(red: 0.78, green: 0.44, blue: 0.00, alpha: 1.0)
        } else {
            dayBadgeLabel.backgroundColor = UIColor(red: 0.56, green: 0.44, blue: 0.92, alpha: 0.14)
            dayBadgeLabel.textColor       = UIColor(red: 0.40, green: 0.28, blue: 0.78, alpha: 1.0)
        }
    }

    // MARK: - Icon Tint (per habit phase / icon)

    private func applyIconTint(for habit: Habit) {
        // Colour the icon circle based on the habit icon name (heuristic colouring)
        let name = habit.icon
        let (bg, fg): (UIColor, UIColor)

        switch true {
        case name.contains("drop")   || name.contains("water"):
            bg = UIColor(red: 0.86, green: 0.94, blue: 1.0,  alpha: 1.0)
            fg = UIColor(red: 0.22, green: 0.60, blue: 0.92, alpha: 1.0)
        case name.contains("book")   || name.contains("pencil"):
            bg = UIColor(red: 0.88, green: 0.95, blue: 0.88, alpha: 1.0)
            fg = UIColor(red: 0.20, green: 0.65, blue: 0.30, alpha: 1.0)
        case name.contains("moon")   || name.contains("bed") || name.contains("zzz"):
            bg = UIColor(red: 0.92, green: 0.88, blue: 1.0,  alpha: 1.0)
            fg = UIColor(red: 0.48, green: 0.32, blue: 0.82, alpha: 1.0)
        case name.contains("heart")  || name.contains("figure"):
            bg = UIColor(red: 1.0,  green: 0.88, blue: 0.90, alpha: 1.0)
            fg = UIColor(red: 0.88, green: 0.25, blue: 0.35, alpha: 1.0)
        case name.contains("hand")   || name.contains("person"):
            bg = UIColor(red: 1.0,  green: 0.93, blue: 0.84, alpha: 1.0)
            fg = UIColor(red: 0.90, green: 0.55, blue: 0.10, alpha: 1.0)
        case name.contains("sun")    || name.contains("star"):
            bg = UIColor(red: 1.0,  green: 0.95, blue: 0.80, alpha: 1.0)
            fg = UIColor(red: 0.94, green: 0.72, blue: 0.06, alpha: 1.0)
        default:
            bg = UIColor(red: 0.93, green: 0.92, blue: 1.0,  alpha: 1.0)
            fg = UIColor(red: 0.42, green: 0.34, blue: 0.82, alpha: 1.0)
        }

        iconContainerView.backgroundColor = bg
        iconImageView.tintColor = fg
    }

    // MARK: - Expand / Collapse

    func setExpanded(_ expanded: Bool, animated: Bool) {
        let applyLayout: () -> Void = {
            self.collapsedBottomConstraint?.isActive = !expanded
            self.expandedBottomConstraint?.isActive  = expanded
            self.expandedContentView.alpha = expanded ? 1 : 0
            self.dividerView.alpha         = expanded ? 1 : 0
            self.cardView.backgroundColor  = expanded
                ? .white
                : UIColor(red: 0.97, green: 0.97, blue: 1.0, alpha: 1.0)
            self.cardView.layer.shadowOpacity = expanded ? 0.10 : 0.07
            self.contentView.layoutIfNeeded()
        }

        if animated {
            if expanded {
                expandedContentView.isHidden = false
                dividerView.isHidden = false
            }
            UIView.animate(
                withDuration: 0.50,
                delay: 0,
                usingSpringWithDamping: 0.80,
                initialSpringVelocity: 0.3,
                options: [.allowUserInteraction],
                animations: applyLayout,
                completion: { _ in
                    self.expandedContentView.isHidden = !expanded
                    self.dividerView.isHidden = !expanded
                }
            )
        } else {
            expandedContentView.isHidden = !expanded
            dividerView.isHidden = !expanded
            applyLayout()
        }
    }

    // MARK: - Checklist

    private func rebuildWeeklyChecklist() {
        checkboxButtons.removeAll()
        weeksStackView.arrangedSubviews.forEach { view in
            weeksStackView.removeArrangedSubview(view)
            view.removeFromSuperview()
        }

        let chunks = stride(from: 0, to: dayStates.count, by: 7).map {
            Array(dayStates[$0..<min($0 + 7, dayStates.count)])
        }

        for chunk in chunks {
            let row = UIStackView()
            row.axis = .horizontal
            row.alignment = .fill
            row.distribution = .fillEqually
            row.spacing = 6

            for state in chunk {
                let button = UIButton(type: .custom)
                button.tag = max(state.dayNumber - 1, 0)
                button.heightAnchor.constraint(equalToConstant: 38).isActive = true
                button.addTarget(self, action: #selector(checkboxTapped(_:)), for: .touchUpInside)
                checkboxButtons.append(button)
                row.addArrangedSubview(button)
            }

            if chunk.count < 7 {
                for _ in chunk.count..<7 {
                    let spacer = UIView()
                    row.addArrangedSubview(spacer)
                }
            }

            weeksStackView.addArrangedSubview(row)
        }

        refreshCheckboxUI()
    }

    private func refreshCheckboxUI() {
        let greenChecked = UIColor(red: 0.18, green: 0.72, blue: 0.32, alpha: 1.0)
        let emptyGray    = UIColor(red: 0.80, green: 0.80, blue: 0.84, alpha: 1.0)
        let lockedGray = UIColor(red: 0.70, green: 0.71, blue: 0.76, alpha: 1.0)

        for (index, button) in checkboxButtons.enumerated() {
            guard index < dayStates.count else { continue }
            let state = dayStates[index]
            let isChecked = state.status == .approved
            var cfg = UIButton.Configuration.plain()
            let symbolConfig = UIImage.SymbolConfiguration(pointSize: 19, weight: .semibold)
            let symbolName: String

            if state.isFuture {
                symbolName = "lock.fill"
                cfg.baseForegroundColor = lockedGray
            } else if isChecked {
                symbolName = "checkmark.square.fill"
                cfg.baseForegroundColor = greenChecked
            } else {
                symbolName = "square"
                cfg.baseForegroundColor = emptyGray
            }

            cfg.image = UIImage(systemName: symbolName, withConfiguration: symbolConfig)
            cfg.title = "\(state.dayNumber)"
            cfg.imagePlacement = .top
            cfg.imagePadding = 2
            cfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
                var copy = attributes
                copy.font = UIFont.systemFont(ofSize: 10, weight: .medium)
                copy.foregroundColor = state.isFuture ? lockedGray : UIColor.secondaryLabel
                return copy
            }
            cfg.contentInsets = NSDirectionalEdgeInsets(top: 4, leading: 2, bottom: 4, trailing: 2)
            button.configuration = cfg
            button.isEnabled = !state.isFuture
            button.alpha = state.isFuture ? 0.58 : 1.0
        }
    }

    @objc private func checkboxTapped(_ sender: UIButton) {
        guard sender.tag < dayStates.count, !dayStates[sender.tag].isFuture else { return }

        let oldState = dayStates[sender.tag]
        let newStatus: HabitStatus = oldState.status == .approved ? .notDone : .approved
        dayStates[sender.tag] = HabitDayState(
            date: oldState.date,
            status: newStatus,
            isScheduled: oldState.isScheduled,
            isFuture: oldState.isFuture,
            dayNumber: oldState.dayNumber
        )

        UIView.transition(
            with: sender,
            duration: 0.20,
            options: [.transitionCrossDissolve, .allowUserInteraction],
            animations: { self.refreshCheckboxUI() }
        )

        updateStatusPill(selectedStatus)
        // Refresh the day badge count
        let checkedCount = dayStates.filter { $0.status == .approved }.count
        styleDayBadge(
            checked: checkedCount,
            total: max(dayStates.count, 1)
        )
        dayBadgeLabel.text = "Day \(checkedCount) of \(dayStates.count)"
        onDayStatusChanged?(oldState.date, newStatus)
    }

    // MARK: - Status Logic

    private func updateStatusPill(_ status: HabitStatus) {
        statusLabel?.text = status.displayText
        applyStatusPill(status)
    }

    private func applyStatusPill(_ status: HabitStatus) {
        switch status {
        case .approved:
            statusLabel?.textColor       = UIColor(red: 0.10, green: 0.58, blue: 0.22, alpha: 1.0)
            statusLabel?.backgroundColor = UIColor(red: 0.20, green: 0.80, blue: 0.40, alpha: 0.13)

        case .pendingApproval:
            statusLabel?.textColor       = UIColor(red: 0.78, green: 0.44, blue: 0.00, alpha: 1.0)
            statusLabel?.backgroundColor = UIColor(red: 1.00, green: 0.74, blue: 0.18, alpha: 0.18)

        case .notDone, .rejected:
            statusLabel?.textColor       = UIColor(red: 0.50, green: 0.50, blue: 0.56, alpha: 1.0)
            statusLabel?.backgroundColor = UIColor(red: 0.90, green: 0.90, blue: 0.94, alpha: 1.0)
        }
    }
}
