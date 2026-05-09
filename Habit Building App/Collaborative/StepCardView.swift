import UIKit

class StepCardView: UIView {
    
    private let iconContainer: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 18
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let stepLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        label.textColor = .black
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let detailLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 15, weight: .regular)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let detailImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 12
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.heightAnchor.constraint(equalToConstant: 160).isActive = true
        return imageView
    }()
    
    private let contentStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 8
        stack.alignment = .leading
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private let mainStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 16
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private var isExpanded = false
    private var themeColor: UIColor = AppTheme.darkGreen
    
    init(stepNumber: Int, title: String, detail: String, iconName: String, largeImageName: String, themeColor: UIColor) {
        super.init(frame: .zero)
        self.themeColor = themeColor
        setupView()
        configure(stepNumber: stepNumber, title: title, detail: detail, iconName: iconName, largeImageName: largeImageName, themeColor: themeColor)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupView() {
        backgroundColor = .white
        layer.cornerRadius = 16
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.04
        layer.shadowRadius = 12
        layer.shadowOffset = CGSize(width: 0, height: 6)
        translatesAutoresizingMaskIntoConstraints = false
        
        detailLabel.isHidden = true
        detailImageView.isHidden = true
        
        contentStack.addArrangedSubview(stepLabel)
        contentStack.addArrangedSubview(titleLabel)
        contentStack.addArrangedSubview(detailLabel)
        
        iconContainer.addSubview(iconImageView)
        
        mainStack.addArrangedSubview(iconContainer)
        mainStack.addArrangedSubview(contentStack)
        mainStack.addArrangedSubview(detailImageView)
        
        addSubview(mainStack)
        
        NSLayoutConstraint.activate([
            iconContainer.widthAnchor.constraint(equalToConstant: 56),
            iconContainer.heightAnchor.constraint(equalToConstant: 56),
            
            iconImageView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 28),
            iconImageView.heightAnchor.constraint(equalToConstant: 28),
            
            detailImageView.widthAnchor.constraint(equalTo: mainStack.widthAnchor, multiplier: 0.45),
            detailImageView.heightAnchor.constraint(equalTo: detailImageView.widthAnchor, multiplier: 0.75),
            
            mainStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            mainStack.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            mainStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16)
        ])
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        addGestureRecognizer(tap)
        isUserInteractionEnabled = true
    }
    
    private func configure(stepNumber: Int, title: String, detail: String, iconName: String, largeImageName: String, themeColor: UIColor) {
        stepLabel.text = "Step \(stepNumber)"
        stepLabel.textColor = themeColor
        
        titleLabel.text = title
        detailLabel.text = detail
        
        iconContainer.backgroundColor = themeColor.withAlphaComponent(0.12)
        
        let config = UIImage.SymbolConfiguration(weight: .bold)
        iconImageView.image = UIImage(systemName: iconName, withConfiguration: config)
        iconImageView.tintColor = themeColor
        
        if let largeImage = UIImage(named: largeImageName) {
            detailImageView.image = largeImage
        } else {
            detailImageView.image = nil
        }
    }
    
    @objc private func handleTap() {
        isExpanded.toggle()
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut) {
            self.detailLabel.isHidden = !self.isExpanded
            self.iconContainer.isHidden = self.isExpanded
            
            if self.isExpanded {
                self.backgroundColor = self.themeColor.withAlphaComponent(0.12)
                self.detailImageView.isHidden = self.detailImageView.image == nil
            } else {
                self.backgroundColor = .white
                self.detailImageView.isHidden = true
            }
            
            self.superview?.layoutIfNeeded()
        }
    }
}
