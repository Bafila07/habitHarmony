import UIKit

final class HabitTableViewCell: UITableViewCell {

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var habitTitleLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel?

    override func awakeFromNib() {
        super.awakeFromNib()
        setupCard()
    }

    func configure(with habit: Habit) {
        habitTitleLabel.text = habit.title
        statusLabel?.text = habit.status.displayText
        applyStyle(for: habit.status)
    }

    private func setupCard() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        cardView.layer.cornerRadius = 16
        cardView.clipsToBounds = true
        cardView.translatesAutoresizingMaskIntoConstraints = false
        setupStatusLabelIfNeeded()

        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            cardView.heightAnchor.constraint(equalToConstant: 56)
        ])
    }

    private func setupStatusLabelIfNeeded() {
        guard statusLabel == nil else { return }

        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        label.textAlignment = .right
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        label.setContentHuggingPriority(.required, for: .horizontal)
        label.translatesAutoresizingMaskIntoConstraints = false

        if let stackView = habitTitleLabel.superview as? UIStackView {
            stackView.alignment = .center
            stackView.distribution = .fill
            stackView.addArrangedSubview(label)
        } else {
            cardView.addSubview(label)

            habitTitleLabel.translatesAutoresizingMaskIntoConstraints = false

            NSLayoutConstraint.activate([
                label.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
                label.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),

                habitTitleLabel.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
                habitTitleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
                habitTitleLabel.trailingAnchor.constraint(lessThanOrEqualTo: label.leadingAnchor, constant: -12)
            ])
        }

        statusLabel = label
    }

    private func applyStyle(for status: HabitStatus) {
        switch status {
        case .approved:
            cardView.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.22)
            habitTitleLabel.textColor = UIColor(red: 0.05, green: 0.32, blue: 0.13, alpha: 1.0)
            statusLabel?.textColor = UIColor.systemGreen
        case .rejected:
            cardView.backgroundColor = UIColor.systemRed.withAlphaComponent(0.18)
            habitTitleLabel.textColor = UIColor(red: 0.55, green: 0.06, blue: 0.06, alpha: 1.0)
            statusLabel?.textColor = UIColor.systemRed
        case .pendingApproval:
            cardView.backgroundColor = UIColor.systemYellow.withAlphaComponent(0.2)
            habitTitleLabel.textColor = UIColor.label
            statusLabel?.textColor = UIColor.systemOrange
        case .notDone:
            cardView.backgroundColor = .white
            habitTitleLabel.textColor = UIColor.label
            statusLabel?.textColor = UIColor.secondaryLabel
        }
    }
}
