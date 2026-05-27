import UIKit

class CollaborativeActivityListCell: UICollectionViewCell {

    @IBOutlet weak var activityImage: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var timeLabel: UILabel!
    @IBOutlet weak var ageLabel: UILabel!
    @IBOutlet weak var materialsLabel: UILabel!
    @IBOutlet weak var statusLabel: PaddingLabel!
    
    var onDelete: ((_ confirm: Bool) -> Void)?
    var isDeletable: Bool = false
    
    private let deleteButtonContainer = UIView()
    private let deleteButton = UIButton()
    private var panGesture: UIPanGestureRecognizer!
    private var originalCenter = CGPoint()
    private var isSwipeRevealed = false
    private let revealWidth: CGFloat = 100

    override func awakeFromNib() {
        super.awakeFromNib()
        setupCardUI()
        setupDeleteUI()
        setupGestures()
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        resetSwipe(animated: false)
        isDeletable = false
        statusLabel.isHidden = false
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        statusLabel.layer.cornerRadius = statusLabel.bounds.height / 2
        ageLabel.layer.cornerRadius = ageLabel.bounds.height / 2
    }

    private func setupCardUI() {

        // Card shape
        contentView.layer.cornerRadius = 18
        contentView.layer.masksToBounds = true
        contentView.backgroundColor = .white

        // Shadow must be on cell layer (NOT contentView)
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.07
        layer.shadowOffset = CGSize(width: 0, height: 6)
        layer.shadowRadius = 14
        layer.masksToBounds = false
        
        activityImage.layer.cornerRadius = 18
        activityImage.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        activityImage.clipsToBounds = true
        activityImage.contentMode = .scaleAspectFill
        
    }
    
    private func setupDeleteUI() {
        deleteButtonContainer.backgroundColor = .clear
        deleteButtonContainer.translatesAutoresizingMaskIntoConstraints = false
        insertSubview(deleteButtonContainer, belowSubview: contentView)
        
        deleteButton.backgroundColor = UIColor.systemRed.withAlphaComponent(0.9)
        deleteButton.layer.cornerRadius = 25
        deleteButton.setImage(UIImage(systemName: "trash.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 18, weight: .bold)), for: .normal)
        deleteButton.tintColor = .white
        deleteButton.translatesAutoresizingMaskIntoConstraints = false
        deleteButton.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
        
        deleteButtonContainer.addSubview(deleteButton)
        
        NSLayoutConstraint.activate([
            deleteButtonContainer.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            deleteButtonContainer.topAnchor.constraint(equalTo: topAnchor),
            deleteButtonContainer.bottomAnchor.constraint(equalTo: bottomAnchor),
            deleteButtonContainer.widthAnchor.constraint(equalToConstant: revealWidth),
            
            deleteButton.centerYAnchor.constraint(equalTo: deleteButtonContainer.centerYAnchor),
            deleteButton.trailingAnchor.constraint(equalTo: deleteButtonContainer.trailingAnchor),
            deleteButton.widthAnchor.constraint(equalToConstant: 50),
            deleteButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    private func setupGestures() {
        panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        panGesture.delegate = self
        addGestureRecognizer(panGesture)
    }
    
    @objc private func deleteTapped() {
        onDelete?(true)
    }
    
    @objc private func handlePan(_ recognizer: UIPanGestureRecognizer) {
        guard isDeletable else { return }
        
        let translation = recognizer.translation(in: self)
        
        switch recognizer.state {
        case .began:
            originalCenter = contentView.center
        case .changed:
            let newX = originalCenter.x + translation.x
            // Only allow swiping left
            if newX < originalCenter.x {
                contentView.center = CGPoint(x: newX, y: originalCenter.y)
                
                // Opacity of delete button based on swipe
                let progress = min(1.0, abs(translation.x) / revealWidth)
                deleteButton.alpha = progress
            }
        case .ended:
            let velocity = recognizer.velocity(in: self)
            let translationX = translation.x
            
            if translationX < -frame.width * 0.6 || velocity.x < -1000 {
                // Full swipe - trigger delete
                triggerFullSwipeDelete()
            } else if translationX < -revealWidth / 2 {
                // Reveal threshold
                revealDelete()
            } else {
                resetSwipe()
            }
        default:
            resetSwipe()
        }
    }
    
    private func revealDelete() {
        isSwipeRevealed = true
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5, options: .curveEaseOut, animations: {
            self.contentView.frame.origin.x = -self.revealWidth
            self.deleteButton.alpha = 1.0
        })
    }
    
    func resetSwipe(animated: Bool = true) {
        isSwipeRevealed = false
        if animated {
            UIView.animate(withDuration: 0.3) {
                self.contentView.frame.origin.x = 0
                self.deleteButton.alpha = 0
            }
        } else {
            contentView.frame.origin.x = 0
            deleteButton.alpha = 0
        }
    }
    
    private func triggerFullSwipeDelete() {
        UIView.animate(withDuration: 0.2, animations: {
            self.contentView.frame.origin.x = -self.frame.width
        }) { _ in
            self.onDelete?(false) // False = skip confirmation
            self.resetSwipe(animated: false)
        }
    }

    func configureCell(with activity: CollaborativeActivityList, showsStatus: Bool = true) {
        titleLabel.text = activity.title
        titleLabel.font = UIFont.systemFont(ofSize: 21, weight: .bold)
        titleLabel.textColor = .label
        titleLabel.numberOfLines = 1
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.86
        
        if let img = UIImage(named: activity.activityImage) {
            activityImage.image = img
        } else if let docsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
            let fileURL = docsURL.appendingPathComponent(activity.activityImage)
            if let img = UIImage(contentsOfFile: fileURL.path) {
                activityImage.image = img
            } else if let symbol = UIImage(systemName: activity.activityImage) {
                activityImage.image = makeSymbolPreview(symbol: symbol, title: activity.title)
            } else {
                activityImage.image = nil
            }
        } else if let symbol = UIImage(systemName: activity.activityImage) {
            activityImage.image = makeSymbolPreview(symbol: symbol, title: activity.title)
        }

        timeLabel.text = "\(activity.timeLabel)"
        ageLabel.text = "\(activity.preferredAge)+ yrs"
        materialsLabel.text = "\(activity.materialsLabel)"

        ageLabel.layer.cornerRadius = ageLabel.bounds.height / 2
        ageLabel.layer.masksToBounds = true

        statusLabel.isHidden = !showsStatus
        guard showsStatus else { return }

        statusLabel.layer.cornerRadius = statusLabel.bounds.height / 2
        statusLabel.layer.masksToBounds = true
        statusLabel.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        
        let playCount = CollaborativeActivityProgressStore.shared.playCount(for: activity.id)
        if playCount == 0 {
            statusLabel.text = "Not Played"
            statusLabel.backgroundColor = UIColor(white: 1.0, alpha: 0.8)
            statusLabel.textColor = AppTheme.darkGreen
        } else {
            statusLabel.text = playCount == 1 ? "Played" : "Played x\(playCount)"
            statusLabel.backgroundColor = AppTheme.darkGreen.withAlphaComponent(0.92)
            statusLabel.textColor = .white
        }
    }

    private func makeSymbolPreview(symbol: UIImage, title: String) -> UIImage {
        let size = CGSize(width: 700, height: 420)
        let renderer = UIGraphicsImageRenderer(size: size)

        return renderer.image { context in
            let rect = CGRect(origin: .zero, size: size)
            let colors = [
                UIColor(red: 0.92, green: 0.98, blue: 0.94, alpha: 1).cgColor,
                UIColor(red: 0.78, green: 0.92, blue: 0.84, alpha: 1).cgColor
            ] as CFArray

            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) {
                context.cgContext.drawLinearGradient(
                    gradient,
                    start: CGPoint(x: rect.minX, y: rect.minY),
                    end: CGPoint(x: rect.maxX, y: rect.maxY),
                    options: []
                )
            }

            let circleRect = CGRect(x: 250, y: 76, width: 200, height: 200)
            context.cgContext.setFillColor(UIColor.white.withAlphaComponent(0.55).cgColor)
            context.cgContext.fillEllipse(in: circleRect)

            let symbolConfig = UIImage.SymbolConfiguration(pointSize: 108, weight: .bold)
            let tintedSymbol = symbol
                .withConfiguration(symbolConfig)
                .withTintColor(AppTheme.darkGreen, renderingMode: .alwaysOriginal)
            tintedSymbol.draw(in: CGRect(x: 296, y: 122, width: 108, height: 108))

            let paragraph = NSMutableParagraphStyle()
            paragraph.alignment = .center
            paragraph.lineBreakMode = .byTruncatingTail

            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 34, weight: .bold),
                .foregroundColor: AppTheme.darkGreen,
                .paragraphStyle: paragraph
            ]
            title.draw(
                in: CGRect(x: 60, y: 300, width: size.width - 120, height: 48),
                withAttributes: attributes
            )
        }
    }
}

extension CollaborativeActivityListCell: UIGestureRecognizerDelegate {
    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if let pan = gestureRecognizer as? UIPanGestureRecognizer {
            let velocity = pan.velocity(in: self)
            return abs(velocity.x) > abs(velocity.y) // Only horizontal pan
        }
        return true
    }
}


class PaddingLabel: UILabel {

    let padding = UIEdgeInsets(top: 4, left: 10, bottom: 4, right: 10)

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: padding))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + padding.left + padding.right,
                      height: size.height + padding.top + padding.bottom)
    }
}
