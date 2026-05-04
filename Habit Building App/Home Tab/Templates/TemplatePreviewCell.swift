import UIKit

class TemplatePreviewCell: UICollectionViewCell {
    
    static let identifier = "TemplatePreviewCell"
    
    // MARK: - UI Elements
    
    private let cardBackground: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 14   // ✅ refined
        
        // Shadow
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.06
        view.layer.shadowOffset = CGSize(width: 0, height: 3)
        view.layer.shadowRadius = 6
        view.layer.masksToBounds = false
        
        // Subtle border
        view.layer.borderWidth = 0.5
        view.layer.borderColor = UIColor.systemGray5.cgColor
        
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let templateImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 12   // ✅ reduced
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let infoContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        label.textColor = .black
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let ageContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 0.95, green: 0.9, blue: 1.0, alpha: 1.0)
        view.layer.cornerRadius = 8
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let ageLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        label.textColor = UIColor(red: 0.5, green: 0.3, blue: 1.0, alpha: 1.0)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // MARK: - Init
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        contentView.subviews.forEach { $0.removeFromSuperview() }
        setupViews()
    }
    
    // MARK: - Setup
    
    private func setupViews() {
        
        contentView.backgroundColor = .clear
        
        contentView.addSubview(cardBackground)
        cardBackground.addSubview(templateImageView)
        cardBackground.addSubview(infoContainer)
        
        infoContainer.addSubview(nameLabel)
        infoContainer.addSubview(ageContainerView)
        ageContainerView.addSubview(ageLabel)
        
        NSLayoutConstraint.activate([
            
            // Card container
            cardBackground.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardBackground.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardBackground.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardBackground.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            // Image (balanced spacing)
            templateImageView.topAnchor.constraint(equalTo: cardBackground.topAnchor, constant: 12),
            templateImageView.leadingAnchor.constraint(equalTo: cardBackground.leadingAnchor, constant: 12),
            templateImageView.trailingAnchor.constraint(equalTo: cardBackground.trailingAnchor, constant: -12),
            templateImageView.heightAnchor.constraint(equalTo: templateImageView.widthAnchor, multiplier: 1.3),
            
            // Info container (tight spacing)
            infoContainer.topAnchor.constraint(equalTo: templateImageView.bottomAnchor, constant: 8),
            infoContainer.leadingAnchor.constraint(equalTo: cardBackground.leadingAnchor, constant: 12),
            infoContainer.trailingAnchor.constraint(equalTo: cardBackground.trailingAnchor, constant: -12),
            infoContainer.bottomAnchor.constraint(equalTo: cardBackground.bottomAnchor, constant: -8),
            
            // Name label
            nameLabel.topAnchor.constraint(equalTo: infoContainer.topAnchor),
            nameLabel.leadingAnchor.constraint(equalTo: infoContainer.leadingAnchor),
            nameLabel.bottomAnchor.constraint(equalTo: infoContainer.bottomAnchor), // ✅ fixes loose space
            
            // Age container
            ageContainerView.centerYAnchor.constraint(equalTo: nameLabel.centerYAnchor),
            ageContainerView.leadingAnchor.constraint(equalTo: nameLabel.trailingAnchor, constant: 8),
            ageContainerView.trailingAnchor.constraint(equalTo: infoContainer.trailingAnchor),
            
            // Age label
            ageLabel.topAnchor.constraint(equalTo: ageContainerView.topAnchor, constant: 4),
            ageLabel.bottomAnchor.constraint(equalTo: ageContainerView.bottomAnchor, constant: -4),
            ageLabel.leadingAnchor.constraint(equalTo: ageContainerView.leadingAnchor, constant: 8),
            ageLabel.trailingAnchor.constraint(equalTo: ageContainerView.trailingAnchor, constant: -8),
        ])
        
        // Priority handling (prevents truncation issues)
        ageLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        ageContainerView.setContentCompressionResistancePriority(.required, for: .horizontal)
        nameLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    }
    
    // MARK: - Configure
    
    func configure(template: UIImage?, name: String, age: String) {
        templateImageView.image = template
        nameLabel.text = name
        ageLabel.text = age
    }
}
