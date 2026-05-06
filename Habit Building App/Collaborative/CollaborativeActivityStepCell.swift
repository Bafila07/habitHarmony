import UIKit

class CollaborativeActivityStepCell: UITableViewCell {

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var stepLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var detailLabel: UILabel!
    @IBOutlet weak var stepImageView: UIImageView!
    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        setupCard()
    }

    private func setupCard() {

        cardView.layer.cornerRadius = 16
        cardView.backgroundColor = UIColor.secondarySystemGroupedBackground
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.05
        cardView.layer.shadowRadius = 8
        cardView.layer.shadowOffset = CGSize(width: 0, height: 4)

        stepLabel.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        stepLabel.textColor = AppTheme.darkGreen

        titleLabel.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        titleLabel.textColor = .label

        detailLabel.font = UIFont.systemFont(ofSize: 15)
        detailLabel.textColor = .secondaryLabel
        detailLabel.numberOfLines = 0
    }

    func configure(with model: CollaborativeActivitySteps, isExpanded: Bool) {

        stepLabel.text = model.stepLabel
        titleLabel.text = model.title
        detailLabel.text = model.detail

        //  SHOW ONLY WHEN EXPANDED
        detailLabel.isHidden = !isExpanded
        stepImageView.isHidden = !isExpanded

        stepImageView.image = UIImage(named: model.imageName)

        cardView.backgroundColor = isExpanded
            ? AppTheme.darkGreen.withAlphaComponent(0.08)
            : UIColor.secondarySystemGroupedBackground
    }
    
}
