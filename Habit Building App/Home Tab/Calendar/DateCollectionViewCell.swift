import UIKit

class DateCollectionViewCell: UICollectionViewCell {
    enum VisualState {
        case selected
        case active
        case upcoming
        case locked
        case past
    }

    @IBOutlet weak var dayLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var selectionIndicatorView: UIView!

    private var currentDate: Date?
    private var visualState: VisualState = .past
    private let selectedBlue = UIColor(red: 0.09, green: 0.40, blue: 0.86, alpha: 1.0)
    private let selectedBlueText = UIColor.white
    private let upcomingPurpleBackground = UIColor(red: 0.92, green: 0.89, blue: 1.0, alpha: 1.0)
    private let upcomingPurpleText = UIColor(red: 0.43, green: 0.28, blue: 0.89, alpha: 1.0)
    private let pastGrayBackground = UIColor(red: 0.92, green: 0.93, blue: 0.97, alpha: 1.0)
    private let pastGrayText = UIColor(red: 0.48, green: 0.50, blue: 0.58, alpha: 1.0)
    private let activeGreenBackground = UIColor(red: 0.90, green: 0.97, blue: 0.88, alpha: 1.0)
    private let activeGreenText = UIColor(red: 0.22, green: 0.58, blue: 0.16, alpha: 1.0)
    private let lockedBackground = UIColor(red: 0.95, green: 0.95, blue: 0.97, alpha: 1.0)
    private let lockedText = UIColor(red: 0.70, green: 0.71, blue: 0.76, alpha: 1.0)

    override func awakeFromNib() {
        super.awakeFromNib()

        contentView.backgroundColor = .clear
        backgroundColor = .clear

        dayLabel.textAlignment = .center
        dateLabel.textAlignment = .center
        dayLabel.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        dateLabel.font = UIFont.systemFont(ofSize: 20, weight: .semibold)
        dayLabel.adjustsFontSizeToFitWidth = true
        dateLabel.adjustsFontSizeToFitWidth = true

        cardView.layer.cornerRadius = 15
        cardView.layer.masksToBounds = true

        selectionIndicatorView.layer.cornerRadius = 3
        selectionIndicatorView.layer.masksToBounds = true
        selectionIndicatorView.isHidden = true

        backgroundView = UIView()
        selectedBackgroundView = UIView()
        selectedBackgroundView?.backgroundColor = .clear
    }

    override var isHighlighted: Bool {
        didSet { updateUI() }
    }

    override var isSelected: Bool {
        didSet { updateUI() }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        currentDate = nil
        visualState = .past
        transform = .identity
    }

    func configure(date: Date, state: VisualState) {
        currentDate = date
        visualState = state

        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        dayLabel.text = formatter.string(from: date).uppercased()

        formatter.dateFormat = "d"
        dateLabel.text = formatter.string(from: date)

        updateUI()
    }

    private func updateUI() {
        guard currentDate != nil else { return }

        contentView.backgroundColor = .clear
        cardView.backgroundColor = .clear
        transform = .identity
        selectionIndicatorView.isHidden = true

        switch visualState {
        case .selected:
            cardView.backgroundColor = selectedBlue
            dayLabel.textColor = selectedBlueText.withAlphaComponent(0.92)
            dateLabel.textColor = selectedBlueText
            selectionIndicatorView.backgroundColor = selectedBlueText
            selectionIndicatorView.isHidden = false
            transform = .identity

        case .active:
            cardView.backgroundColor = activeGreenBackground
            dayLabel.textColor = activeGreenText.withAlphaComponent(0.86)
            dateLabel.textColor = activeGreenText

        case .upcoming:
            cardView.backgroundColor = upcomingPurpleBackground
            dayLabel.textColor = upcomingPurpleText.withAlphaComponent(0.85)
            dateLabel.textColor = upcomingPurpleText

        case .locked:
            cardView.backgroundColor = lockedBackground
            dayLabel.textColor = lockedText
            dateLabel.textColor = lockedText

        case .past:
            cardView.backgroundColor = pastGrayBackground
            dayLabel.textColor = pastGrayText
            dateLabel.textColor = pastGrayText
        }
    }
}
