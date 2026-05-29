import UIKit

final class MemoryPreviewViewController: UIViewController {

    private let previewImage: UIImage
    private let titleText: String
    private let tagText: String
    private let descriptionText: String
    private let date: Date?
    private let shareAction: ((MemoryPreviewViewController) -> Void)?
    private let showsInfoPanel: Bool

    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let infoContainer: UIView = {
        let view = UIView()
        view.backgroundColor = AppTheme.background
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.textColor = AppTheme.darkGreen
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let dateLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        label.textColor = AppTheme.mutedText
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let tagLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        label.textColor = AppTheme.darkGreen
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        label.textColor = .label
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let compactTitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.textColor = AppTheme.darkGreen
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.85
        label.numberOfLines = 1
        return label
    }()

    private let collageContainerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .clear
        return view
    }()

    init(
        memory: MemoryCardDisplay,
        showsInfoPanel: Bool = true,
        shareAction: ((MemoryPreviewViewController) -> Void)? = nil
    ) {
        self.previewImage = memory.image
        self.titleText = memory.title
        self.tagText = memory.tag
        self.descriptionText = memory.details
        self.date = memory.date
        self.shareAction = shareAction
        self.showsInfoPanel = showsInfoPanel
        super.init(nibName: nil, bundle: nil)
    }

    init(
        image: UIImage,
        titleText: String,
        tagText: String = "",
        descriptionText: String,
        date: Date? = nil,
        showsInfoPanel: Bool = true,
        shareAction: ((MemoryPreviewViewController) -> Void)? = nil
    ) {
        self.previewImage = image
        self.titleText = titleText
        self.tagText = tagText
        self.descriptionText = descriptionText
        self.date = date
        self.shareAction = shareAction
        self.showsInfoPanel = showsInfoPanel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        configure()
    }

    private func setupUI() {
        view.backgroundColor = AppTheme.background

        if shareAction != nil {
            navigationItem.rightBarButtonItem = UIBarButtonItem(
                image: UIImage(systemName: "checkmark"),
                style: .plain,
                target: self,
                action: #selector(shareTapped)
            )
            navigationItem.rightBarButtonItem?.tintColor = AppTheme.darkGreen
        }

        navigationController?.navigationBar.tintColor = AppTheme.darkGreen
        navigationController?.navigationBar.titleTextAttributes = [
            .foregroundColor: AppTheme.darkGreen,
            .font: UIFont.systemFont(ofSize: 17, weight: .bold)
        ]

        if !showsInfoPanel {
            navigationController?.navigationBar.prefersLargeTitles = false
            navigationItem.largeTitleDisplayMode = .never
            compactTitleLabel.text = titleText
            navigationItem.titleView = compactTitleLabel
            imageView.backgroundColor = .clear
        }

        view.addSubview(collageContainerView)
        collageContainerView.addSubview(imageView)

        if showsInfoPanel {
            view.addSubview(infoContainer)
            infoContainer.addSubview(titleLabel)
            infoContainer.addSubview(dateLabel)
            infoContainer.addSubview(tagLabel)
            infoContainer.addSubview(descriptionLabel)

            let imageHeight = UIScreen.main.bounds.height * 0.55

            NSLayoutConstraint.activate([
                imageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
                imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                imageView.heightAnchor.constraint(equalToConstant: imageHeight),

                infoContainer.topAnchor.constraint(equalTo: imageView.bottomAnchor),
                infoContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                infoContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                infoContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor),

                titleLabel.topAnchor.constraint(equalTo: infoContainer.topAnchor, constant: 20),
                titleLabel.leadingAnchor.constraint(equalTo: infoContainer.leadingAnchor, constant: 20),
                titleLabel.trailingAnchor.constraint(equalTo: infoContainer.trailingAnchor, constant: -20),

                dateLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
                dateLabel.leadingAnchor.constraint(equalTo: infoContainer.leadingAnchor, constant: 20),
                dateLabel.trailingAnchor.constraint(equalTo: infoContainer.trailingAnchor, constant: -20),

                tagLabel.topAnchor.constraint(equalTo: dateLabel.bottomAnchor, constant: 12),
                tagLabel.leadingAnchor.constraint(equalTo: infoContainer.leadingAnchor, constant: 20),
                tagLabel.trailingAnchor.constraint(equalTo: infoContainer.trailingAnchor, constant: -20),

                descriptionLabel.topAnchor.constraint(equalTo: tagLabel.bottomAnchor, constant: 10),
                descriptionLabel.leadingAnchor.constraint(equalTo: infoContainer.leadingAnchor, constant: 20),
                descriptionLabel.trailingAnchor.constraint(equalTo: infoContainer.trailingAnchor, constant: -20)
            ])
        } else {
            let aspectRatio = previewImage.size.height / max(previewImage.size.width, 1)
            let safeArea = view.safeAreaLayoutGuide

            NSLayoutConstraint.activate([
                collageContainerView.topAnchor.constraint(greaterThanOrEqualTo: safeArea.topAnchor, constant: 12),
                collageContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
                collageContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
                collageContainerView.heightAnchor.constraint(equalTo: collageContainerView.widthAnchor, multiplier: aspectRatio),
                collageContainerView.centerYAnchor.constraint(equalTo: safeArea.centerYAnchor),
                collageContainerView.bottomAnchor.constraint(lessThanOrEqualTo: safeArea.bottomAnchor, constant: -16),

                imageView.topAnchor.constraint(equalTo: collageContainerView.topAnchor),
                imageView.leadingAnchor.constraint(equalTo: collageContainerView.leadingAnchor),
                imageView.trailingAnchor.constraint(equalTo: collageContainerView.trailingAnchor),
                imageView.bottomAnchor.constraint(equalTo: collageContainerView.bottomAnchor)
            ])
        }
    }

    private func configure() {
        imageView.image = previewImage
        titleLabel.text = titleText
        tagLabel.text = tagText.isEmpty ? nil : "Tag: \(tagText)"
        descriptionLabel.text = descriptionText.isEmpty ? "No description added yet." : descriptionText

        if let date {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            dateLabel.text = formatter.string(from: date)
        } else {
            dateLabel.text = nil
        }
    }

    @objc private func shareTapped() {
        shareAction?(self)
    }

    func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
