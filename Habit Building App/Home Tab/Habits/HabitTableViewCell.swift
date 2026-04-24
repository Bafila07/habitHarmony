import UIKit

final class HabitTableViewCell: UITableViewCell {

    static let reuseID = "HabitTableViewCell"

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var iconContainerView: UIView!
    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var habitTitleLabel: UILabel!
    @IBOutlet weak var statusLabel: TagPaddingLabel?

    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }

    func configure(with habit: Habit) {
        habitTitleLabel.text = habit.title
        iconImageView.image = UIImage(systemName: habit.icon) ?? UIImage(systemName: "star.fill")
        statusLabel?.text = habit.status.displayText
        applyStyle(for: habit.status)
    }

    private func setupUI() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        cardView.layer.cornerRadius = 18
        cardView.layer.masksToBounds = false
        contentView.clipsToBounds = true

        // Subtle shadow for premium feel
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOffset = CGSize(width: 0, height: 2)
        cardView.layer.shadowRadius = 4
        cardView.layer.shadowOpacity = 0.05

        iconContainerView.layer.cornerRadius = 12
        iconContainerView.backgroundColor = .white

        iconImageView.contentMode = .scaleAspectFit
        iconImageView.tintColor = .systemGreen

        habitTitleLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)

        // Capsule badge setup
        statusLabel?.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        statusLabel?.textAlignment = .center
        statusLabel?.clipsToBounds = true
        statusLabel?.layer.cornerRadius = 11  // half of ~22pt height = perfect pill
    }

    private func applyStyle(for status: HabitStatus) {
        switch status {
        case .approved:
            cardView.backgroundColor = UIColor(red: 0.88, green: 0.96, blue: 0.91, alpha: 1.0)
            habitTitleLabel.textColor = UIColor(red: 0.05, green: 0.32, blue: 0.13, alpha: 1.0)
            iconImageView.tintColor = UIColor(red: 0.20, green: 0.60, blue: 0.35, alpha: 1.0)
            statusLabel?.textColor = UIColor(red: 0.10, green: 0.48, blue: 0.24, alpha: 1.0)
            statusLabel?.backgroundColor = UIColor(red: 0.82, green: 0.96, blue: 0.87, alpha: 1.0)

        case .rejected:
            cardView.backgroundColor = UIColor(red: 1.00, green: 0.92, blue: 0.92, alpha: 1.0)
            habitTitleLabel.textColor = UIColor(red: 0.60, green: 0.10, blue: 0.10, alpha: 1.0)
            iconImageView.tintColor = .systemRed
            statusLabel?.textColor = UIColor(red: 0.75, green: 0.10, blue: 0.10, alpha: 1.0)
            statusLabel?.backgroundColor = UIColor(red: 1.00, green: 0.82, blue: 0.82, alpha: 1.0)

        case .pendingApproval:
            cardView.backgroundColor = UIColor(red: 1.00, green: 0.97, blue: 0.88, alpha: 1.0)
            habitTitleLabel.textColor = .label
            iconImageView.tintColor = .systemOrange
            statusLabel?.textColor = UIColor(red: 0.82, green: 0.48, blue: 0.00, alpha: 1.0)
            statusLabel?.backgroundColor = UIColor(red: 1.00, green: 0.92, blue: 0.76, alpha: 1.0)

        case .notDone:
            cardView.backgroundColor = UIColor.secondarySystemGroupedBackground
            habitTitleLabel.textColor = .label
            iconImageView.tintColor = .systemGray
            statusLabel?.textColor = .secondaryLabel
            statusLabel?.backgroundColor = UIColor.systemGray5
        }
    }
}
