import UIKit

final class HabitTableViewCell: UITableViewCell {

    static let reuseID = "HabitTableViewCell"

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var iconContainerView: UIView!
    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var habitTitleLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel?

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

        // Add subtle shadow for premium feel
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOffset = CGSize(width: 0, height: 2)
        cardView.layer.shadowRadius = 4
        cardView.layer.shadowOpacity = 0.05

        iconContainerView.layer.cornerRadius = 12
        iconContainerView.backgroundColor = .white

        iconImageView.contentMode = .scaleAspectFit
        iconImageView.tintColor = .systemGreen

        habitTitleLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)

        statusLabel?.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
    }

    private func applyStyle(for status: HabitStatus) {
        switch status {
        case .approved:
            cardView.backgroundColor = UIColor(red: 0.88, green: 0.96, blue: 0.91, alpha: 1.0)  // Light green
            habitTitleLabel.textColor = UIColor(red: 0.05, green: 0.32, blue: 0.13, alpha: 1.0)
            statusLabel?.textColor = UIColor(red: 0.20, green: 0.60, blue: 0.35, alpha: 1.0)
            iconImageView.tintColor = UIColor(red: 0.20, green: 0.60, blue: 0.35, alpha: 1.0)

        case .rejected:
            cardView.backgroundColor = UIColor(red: 1.00, green: 0.92, blue: 0.92, alpha: 1.0)  // Light red
            habitTitleLabel.textColor = UIColor(red: 0.60, green: 0.10, blue: 0.10, alpha: 1.0)
            statusLabel?.textColor = .systemRed
            iconImageView.tintColor = .systemRed

        case .pendingApproval:
            cardView.backgroundColor = UIColor(red: 1.00, green: 0.97, blue: 0.88, alpha: 1.0)  // Light orange
            habitTitleLabel.textColor = .label
            statusLabel?.textColor = .systemOrange
            iconImageView.tintColor = .systemOrange

        case .notDone:
            cardView.backgroundColor = UIColor.secondarySystemGroupedBackground
            habitTitleLabel.textColor = .label
            statusLabel?.textColor = .secondaryLabel
            iconImageView.tintColor = .systemGray
        }
    }
}
