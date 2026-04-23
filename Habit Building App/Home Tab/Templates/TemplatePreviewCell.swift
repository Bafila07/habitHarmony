import UIKit

class TemplatePreviewCell: UICollectionViewCell {

    @IBOutlet weak var templateImageView: UIImageView!
    @IBOutlet weak var mainStackView: UIStackView!
    @IBOutlet weak var habitStackView: UIView!
    @IBOutlet weak var checkboxStackView: UIStackView!

    func configure(template: UIImage) {
        templateImageView.image = template
    }
    
}
