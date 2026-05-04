import UIKit

class CollaborativeActivityStepsViewController: UIViewController {

    var activity: CollaborativeActivityList?
    private var isMarkedAsDone = false
    
    // UI Elements
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let contentStackView = UIStackView()
    
    private let backButton: UIButton = {
        let button = UIButton()
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)
        button.setImage(UIImage(systemName: "chevron.left", withConfiguration: config), for: .normal)
        button.tintColor = .black
        button.backgroundColor = .white
        button.layer.cornerRadius = 22
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = 0.08
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 8
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let bottomContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let actionButton: UIButton = {
        let button = UIButton(type: .system)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .bold)
        button.layer.cornerRadius = 24
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        
        setupLayout()
        configureData()
        
        // Initial state
        isMarkedAsDone = false
        updateActionButtonState()
        
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
        actionButton.addTarget(self, action: #selector(actionButtonTapped), for: .touchUpInside)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: true)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: true)
    }
    
    @objc private func backTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func actionButtonTapped() {
        if !isMarkedAsDone {
            isMarkedAsDone = true
            if let activity = activity {
                CollaborativeActivityProgressStore.shared.markDone(for: activity.id)
            }
            UIView.animate(withDuration: 0.3) {
                self.updateActionButtonState()
            }
        } else {
            presentCaptureCoordinator()
        }
    }
    
    private func updateActionButtonState() {
        if isMarkedAsDone {
            actionButton.setTitle("Capture Moment", for: .normal)
            actionButton.setTitleColor(.systemBlue, for: .normal)
            actionButton.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.12)
            
            let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)
            actionButton.setImage(UIImage(systemName: "camera.fill", withConfiguration: config), for: .normal)
            actionButton.tintColor = .systemBlue
            actionButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -12, bottom: 0, right: 0)
            actionButton.titleEdgeInsets = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: 0)
        } else {
            actionButton.setTitle("Mark as Done", for: .normal)
            actionButton.setTitleColor(.systemGreen, for: .normal)
            actionButton.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.12)
            
            let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)
            actionButton.setImage(UIImage(systemName: "checkmark.circle.fill", withConfiguration: config), for: .normal)
            actionButton.tintColor = .systemGreen
            actionButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -12, bottom: 0, right: 0)
            actionButton.titleEdgeInsets = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: 0)
        }
    }
    
    private func presentCaptureCoordinator() {
        let storyboard = UIStoryboard(name: "ScrapbookScreens", bundle: nil)
        guard let scrapbookVC = storyboard.instantiateViewController(
            withIdentifier: "captureScrapbook"
        ) as? ScrapbookViewController else {
            return
        }

        let nav = UINavigationController(rootViewController: scrapbookVC)
        nav.modalPresentationStyle = .overFullScreen
        nav.setNavigationBarHidden(true, animated: false)
        nav.view.backgroundColor = .clear
        nav.modalTransitionStyle = .crossDissolve
        present(nav, animated: true)
    }
    
    private func setupLayout() {
        scrollView.contentInsetAdjustmentBehavior = .never
        
        view.addSubview(scrollView)
        view.addSubview(bottomContainerView)
        view.addSubview(backButton)
        
        scrollView.addSubview(contentView)
        contentView.addSubview(contentStackView)
        bottomContainerView.addSubview(actionButton)
        
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        contentStackView.translatesAutoresizingMaskIntoConstraints = false
        
        contentStackView.axis = .vertical
        contentStackView.spacing = 16
        
        NSLayoutConstraint.activate([
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),
            
            bottomContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomContainerView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            actionButton.topAnchor.constraint(equalTo: bottomContainerView.topAnchor, constant: 16),
            actionButton.leadingAnchor.constraint(equalTo: bottomContainerView.leadingAnchor, constant: 20),
            actionButton.trailingAnchor.constraint(equalTo: bottomContainerView.trailingAnchor, constant: -20),
            actionButton.heightAnchor.constraint(equalToConstant: 54),
            actionButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: bottomContainerView.topAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            contentStackView.topAnchor.constraint(equalTo: contentView.topAnchor),
            contentStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            contentStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            contentStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
    }
    
    private func configureData() {
        guard let activity = activity else { return }
        
        let header = createHeaderView(title: activity.title, description: activity.description)
        contentStackView.addArrangedSubview(header)
        
        let themeColors: [UIColor] = [
            UIColor(red: 0.1, green: 0.5, blue: 0.95, alpha: 1.0), // Blue
            UIColor(red: 0.2, green: 0.7, blue: 0.35, alpha: 1.0), // Green
            UIColor(red: 0.9, green: 0.55, blue: 0.1, alpha: 1.0), // Orange
            UIColor(red: 0.65, green: 0.35, blue: 0.85, alpha: 1.0)  // Purple
        ]
        let defaultIcons = ["face.smiling", "bubble.left.and.bubble.right", "hand.wave", "star"]
        
        let filteredSteps = activity.steps.filter { $0.title != "Why It Helps" && $0.stepLabel != "Benefits" }
        for (index, step) in filteredSteps.enumerated() {
            let color = themeColors[index % themeColors.count]
            let defaultIcon = defaultIcons[index % defaultIcons.count]
            
            let card = StepCardView(
                stepNumber: index + 1,
                title: step.title,
                detail: step.detail,
                iconName: defaultIcon,
                largeImageName: step.imageName,
                themeColor: color
            )
            contentStackView.addArrangedSubview(card)
        }
        
        let spacer = UIView()
        spacer.heightAnchor.constraint(equalToConstant: 12).isActive = true
        contentStackView.addArrangedSubview(spacer)
        
        let benefitsView = createBenefitsView(benefits: activity.customBenefits ?? [])
        contentStackView.addArrangedSubview(benefitsView)
    }
    
    private func createHeaderView(title: String, description: String) -> UIView {
        let container = UIView()
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        titleLabel.numberOfLines = 0
        titleLabel.textColor = UIColor(red: 0.05, green: 0.1, blue: 0.2, alpha: 1.0)
        
        let descLabel = UILabel()
        descLabel.text = description
        descLabel.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        descLabel.numberOfLines = 0
        descLabel.textColor = .secondaryLabel
        
        let textStack = UIStackView(arrangedSubviews: [titleLabel, descLabel])
        textStack.axis = .vertical
        textStack.spacing = 12
        textStack.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(textStack)
        
        let topSpacer = UIView()
        topSpacer.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(topSpacer)
        
        NSLayoutConstraint.activate([
            topSpacer.topAnchor.constraint(equalTo: container.topAnchor),
            topSpacer.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            topSpacer.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            topSpacer.heightAnchor.constraint(equalToConstant: 120), // Fixes back button overlap
            
            textStack.topAnchor.constraint(equalTo: topSpacer.bottomAnchor, constant: 8),
            textStack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            textStack.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            textStack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -20)
        ])
        
        return container
    }
    
    private func createBenefitsView(benefits: [ActivityBenefit]) -> UIView {
        let container = UIView()
        container.backgroundColor = UIColor(red: 0.96, green: 0.96, blue: 0.99, alpha: 1.0)
        container.layer.cornerRadius = 24
        
        let headerStack = UIStackView()
        headerStack.axis = .horizontal
        headerStack.spacing = 10
        headerStack.alignment = .center
        
        let iconContainer = UIView()
        let purpleColor = UIColor(red: 0.55, green: 0.45, blue: 0.95, alpha: 1.0)
        iconContainer.backgroundColor = purpleColor.withAlphaComponent(0.2)
        iconContainer.layer.cornerRadius = 14
        iconContainer.translatesAutoresizingMaskIntoConstraints = false
        iconContainer.widthAnchor.constraint(equalToConstant: 28).isActive = true
        iconContainer.heightAnchor.constraint(equalToConstant: 28).isActive = true
        
        let heartIcon = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 14, weight: .bold)
        heartIcon.image = UIImage(systemName: "heart.fill", withConfiguration: config)
        heartIcon.tintColor = purpleColor
        heartIcon.translatesAutoresizingMaskIntoConstraints = false
        
        iconContainer.addSubview(heartIcon)
        NSLayoutConstraint.activate([
            heartIcon.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            heartIcon.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor)
        ])
        
        let headerLabel = UILabel()
        headerLabel.text = "Benefits of Check-In"
        headerLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        headerLabel.textColor = UIColor(red: 0.05, green: 0.1, blue: 0.2, alpha: 1.0)
        
        headerStack.addArrangedSubview(iconContainer)
        headerStack.addArrangedSubview(headerLabel)
        
        let columnsStack = UIStackView()
        columnsStack.axis = .horizontal
        columnsStack.alignment = .fill
        
        var colViews: [UIView] = []
        
        for benefit in benefits {
            let col = UIStackView()
            col.axis = .vertical
            col.spacing = 8
            col.alignment = .center
            
            let icon = UIImageView()
            let iconConfig = UIImage.SymbolConfiguration(pointSize: 26, weight: .regular)
            icon.image = UIImage(systemName: benefit.iconName, withConfiguration: iconConfig)
            icon.tintColor = purpleColor
            
            let title = UILabel()
            title.text = benefit.title
            title.font = UIFont.systemFont(ofSize: 12, weight: .bold)
            title.textColor = .black
            title.textAlignment = .center
            title.numberOfLines = 0
            
            let subtitle = UILabel()
            subtitle.text = benefit.subtitle
            subtitle.font = UIFont.systemFont(ofSize: 10, weight: .regular)
            subtitle.textColor = .secondaryLabel
            subtitle.textAlignment = .center
            subtitle.numberOfLines = 0
            
            col.addArrangedSubview(icon)
            col.addArrangedSubview(title)
            col.addArrangedSubview(subtitle)
            
            colViews.append(col)
        }
        
        for (index, colView) in colViews.enumerated() {
            columnsStack.addArrangedSubview(colView)
            
            // Add a vertical divider if it's not the last column
            if index < colViews.count - 1 {
                let dividerWrapper = UIView()
                let divider = UIView()
                divider.backgroundColor = UIColor(red: 0.85, green: 0.85, blue: 0.92, alpha: 1.0)
                divider.translatesAutoresizingMaskIntoConstraints = false
                dividerWrapper.addSubview(divider)
                
                NSLayoutConstraint.activate([
                    divider.centerXAnchor.constraint(equalTo: dividerWrapper.centerXAnchor),
                    divider.topAnchor.constraint(equalTo: dividerWrapper.topAnchor, constant: 8),
                    divider.bottomAnchor.constraint(equalTo: dividerWrapper.bottomAnchor, constant: -8),
                    divider.widthAnchor.constraint(equalToConstant: 1)
                ])
                
                dividerWrapper.widthAnchor.constraint(equalToConstant: 16).isActive = true
                columnsStack.addArrangedSubview(dividerWrapper)
            }
        }
        
        // Ensure equal widths for the content columns
        for i in 1..<colViews.count {
            colViews[i].widthAnchor.constraint(equalTo: colViews[0].widthAnchor).isActive = true
        }
        
        let mainStack = UIStackView(arrangedSubviews: [headerStack, columnsStack])
        mainStack.axis = .vertical
        mainStack.spacing = 20
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(mainStack)
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: container.topAnchor, constant: 20),
            mainStack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            mainStack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -20)
        ])
        
        return container
    }
}
