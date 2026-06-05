//
//  ProfileViewController.swift
//  Habit Building App
//
//  Created by GEU on 29/05/26.
//

import UIKit

class ProfileViewController: UIViewController {

    // MARK: - Properties
    var profile: UserProfile?

    // MARK: - UI Components
    private let scrollView: UIScrollView = {
        let scroll = UIScrollView()
        scroll.backgroundColor = .clear
        scroll.alwaysBounceVertical = true
        scroll.showsVerticalScrollIndicator = false
        scroll.translatesAutoresizingMaskIntoConstraints = false
        return scroll
    }()

    private let contentView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    // Custom Top Navigation
    private let navBarContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let backButton: UIButton = {
        let button = UIButton(type: .system)
        
        let config = UIImage.SymbolConfiguration(pointSize: 16, weight: .semibold)
        let chevron = UIImage(systemName: "chevron.left", withConfiguration: config)
        
        button.setImage(chevron, for: .normal)
        button.tintColor = .black
        button.backgroundColor = .white
        button.layer.cornerRadius = 22
        
        // Centered chevron alignment
        button.contentHorizontalAlignment = .center
        
        // Soft Elegant Shadow
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = 0.06
        button.layer.shadowOffset = CGSize(width: 0, height: 3)
        button.layer.shadowRadius = 6
        
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let notificationBellContainer: UIView = {
        let view = UIView()
        view.backgroundColor = AppTheme.cardBackground
        view.layer.cornerRadius = 22
        
        // Soft Shadow
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.08
        view.layer.shadowOffset = CGSize(width: 0, height: 4)
        view.layer.shadowRadius = 8
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let notificationBellButton: UIButton = {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .regular)
        button.setImage(UIImage(systemName: "bell", withConfiguration: config), for: .normal)
        button.tintColor = .black
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let notificationBadgeDot: UIView = {
        let view = UIView()
        view.backgroundColor = AppTheme.primaryGreen
        view.layer.cornerRadius = 4.5
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    // Leaf Background Decoration (mockup leaf styling)
    private let leafDecorContainer: UIView = {
        let view = UIView()
        view.clipsToBounds = false
        view.isUserInteractionEnabled = false
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    // Profile Header Section
    private let avatarContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let avatarCircle: UIView = {
        let view = UIView()
        view.backgroundColor = AppTheme.darkGreen
        view.layer.cornerRadius = 40
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let avatarImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 40
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.isHidden = true
        return iv
    }()

    private let avatarLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 28, weight: .semibold)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let editAvatarButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .white
        button.layer.cornerRadius = 14
        
        // Soft Shadow
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = 0.15
        button.layer.shadowOffset = CGSize(width: 0, height: 2)
        button.layer.shadowRadius = 4
        
        let config = UIImage.SymbolConfiguration(pointSize: 11, weight: .semibold)
        button.setImage(UIImage(systemName: "pencil", withConfiguration: config), for: .normal)
        button.tintColor = AppTheme.darkGreen
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let profileDetailsStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.alignment = .leading
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        label.textColor = AppTheme.darkGreen
        label.numberOfLines = 1
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.8
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let roleBadgeContainer: UIView = {
        let view = UIView()
        view.backgroundColor = AppTheme.softGreenBackground
        view.layer.cornerRadius = 13
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let roleBadgeStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private let roleBadgeIcon: UIImageView = {
        let iv = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 10, weight: .semibold)
        iv.image = UIImage(systemName: "person.fill", withConfiguration: config)
        iv.tintColor = AppTheme.primaryGreen
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let roleBadgeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 11, weight: .semibold)
        label.textColor = AppTheme.darkGreen
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let ageStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private let ageIcon: UIImageView = {
        let iv = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 13, weight: .regular)
        iv.image = UIImage(systemName: "calendar", withConfiguration: config)
        iv.tintColor = .secondaryLabel
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let ageLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    // Cards Stack
    private let mainCardsStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    // Child Card Properties
    private let childNameValueLabel = UILabel()
    private let childDobValueLabel = UILabel()
    private let childGenderValueLabel = UILabel()
    private let childAgeValueLabel = UILabel()
    private let childCountValueLabel = UILabel()

    // Email, DOB, Role labels
    private let emailValueLabel = UILabel()
    private let dobValueLabel = UILabel()
    private let roleValueLabel = UILabel()
    private let languageValueLabel = UILabel()
    
    private let notificationSwitch: UISwitch = {
        let toggle = UISwitch()
        toggle.onTintColor = AppTheme.primaryGreen
        toggle.translatesAutoresizingMaskIntoConstraints = false
        return toggle
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupMainBackground()
        setupLayout()
        setupLeafDecoration()
        setupActions()
        refreshUI()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: true)
        refreshUI()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: true)
    }

    // MARK: - Setup UI
    private func setupMainBackground() {
        view.backgroundColor = AppTheme.background
    }

    private func setupLayout() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        // Add custom nav bar to main view, overlayed on top, so it stays fixed or scrolls.
        // Let's place it inside the scrollView so it scrolls naturally, or outside.
        // Mockup shows it scrollable or sticky; let's put it on the view directly for a sticky professional look!
        view.addSubview(navBarContainer)
        navBarContainer.addSubview(backButton)

        // Setup Constraints for Sticky Nav Bar
        NSLayoutConstraint.activate([
            navBarContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 4),
            navBarContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            navBarContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            navBarContainer.heightAnchor.constraint(equalToConstant: 54),

            backButton.leadingAnchor.constraint(equalTo: navBarContainer.leadingAnchor, constant: 4),
            backButton.centerYAnchor.constraint(equalTo: navBarContainer.centerYAnchor),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),

            // Scroll View Layout
            scrollView.topAnchor.constraint(equalTo: navBarContainer.bottomAnchor, constant: 8),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])

        // Add Header Components
        contentView.addSubview(leafDecorContainer)
        contentView.addSubview(avatarContainer)
        avatarContainer.addSubview(avatarCircle)
        avatarCircle.addSubview(avatarImageView)
        avatarCircle.addSubview(avatarLabel)
        avatarContainer.addSubview(editAvatarButton)

        contentView.addSubview(profileDetailsStack)
        profileDetailsStack.addArrangedSubview(nameLabel)
        profileDetailsStack.addArrangedSubview(roleBadgeContainer)
        roleBadgeContainer.addSubview(roleBadgeStack)
        roleBadgeStack.addArrangedSubview(roleBadgeIcon)
        roleBadgeStack.addArrangedSubview(roleBadgeLabel)
        
        profileDetailsStack.addArrangedSubview(ageStack)
        ageStack.addArrangedSubview(ageIcon)
        ageStack.addArrangedSubview(ageLabel)

        // Setup Header Constraints
        avatarCircle.fillSuperview()
        avatarImageView.fillSuperview()

        NSLayoutConstraint.activate([
            // Leaf Decor on right background
            leafDecorContainer.topAnchor.constraint(equalTo: contentView.topAnchor, constant: -10),
            leafDecorContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: 15),
            leafDecorContainer.widthAnchor.constraint(equalToConstant: 140),
            leafDecorContainer.heightAnchor.constraint(equalToConstant: 160),

            avatarContainer.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            avatarContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            avatarContainer.widthAnchor.constraint(equalToConstant: 80),
            avatarContainer.heightAnchor.constraint(equalToConstant: 80),
            
            avatarLabel.centerXAnchor.constraint(equalTo: avatarCircle.centerXAnchor),
            avatarLabel.centerYAnchor.constraint(equalTo: avatarCircle.centerYAnchor),

            editAvatarButton.trailingAnchor.constraint(equalTo: avatarContainer.trailingAnchor, constant: 4),
            editAvatarButton.bottomAnchor.constraint(equalTo: avatarContainer.bottomAnchor, constant: 4),
            editAvatarButton.widthAnchor.constraint(equalToConstant: 28),
            editAvatarButton.heightAnchor.constraint(equalToConstant: 28),

            profileDetailsStack.centerYAnchor.constraint(equalTo: avatarContainer.centerYAnchor),
            profileDetailsStack.leadingAnchor.constraint(equalTo: avatarContainer.trailingAnchor, constant: 16),
            profileDetailsStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            roleBadgeStack.topAnchor.constraint(equalTo: roleBadgeContainer.topAnchor, constant: 3),
            roleBadgeStack.bottomAnchor.constraint(equalTo: roleBadgeContainer.bottomAnchor, constant: -3),
            roleBadgeStack.leadingAnchor.constraint(equalTo: roleBadgeContainer.leadingAnchor, constant: 8),
            roleBadgeStack.trailingAnchor.constraint(equalTo: roleBadgeContainer.trailingAnchor, constant: -8),
        ])

        // Add main scrollable cards stack
        contentView.addSubview(mainCardsStack)
        NSLayoutConstraint.activate([
            mainCardsStack.topAnchor.constraint(equalTo: avatarContainer.bottomAnchor, constant: 36),
            mainCardsStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            mainCardsStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            mainCardsStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])

        buildFeatureCards()
    }

    private func setupLeafDecoration() {
        // Draw leaves programmatically using layers or light SF images to represent the gorgeous plant illustration on the right
        let colors = [
            AppTheme.primaryGreen.withAlphaComponent(0.12),
            AppTheme.lightGreen.withAlphaComponent(0.18),
            AppTheme.darkGreen.withAlphaComponent(0.08)
        ]
        
        let scales: [CGFloat] = [1.2, 0.9, 0.7, 0.5]
        let rotations: [CGFloat] = [0.2, -0.4, 0.6, -0.1]
        let offsets: [CGPoint] = [
            CGPoint(x: 40, y: 30),
            CGPoint(x: 10, y: 70),
            CGPoint(x: 80, y: 80),
            CGPoint(x: 20, y: 120)
        ]

        for i in 0..<4 {
            let iv = UIImageView(image: UIImage(systemName: "leaf.fill"))
            iv.tintColor = colors[i % colors.count]
            iv.contentMode = .scaleAspectFit
            iv.translatesAutoresizingMaskIntoConstraints = false
            leafDecorContainer.addSubview(iv)
            
            NSLayoutConstraint.activate([
                iv.trailingAnchor.constraint(equalTo: leafDecorContainer.trailingAnchor, constant: -offsets[i].x),
                iv.topAnchor.constraint(equalTo: leafDecorContainer.topAnchor, constant: offsets[i].y),
                iv.widthAnchor.constraint(equalToConstant: 45 * scales[i]),
                iv.heightAnchor.constraint(equalToConstant: 45 * scales[i])
            ])
            
            iv.transform = CGAffineTransform(rotationAngle: rotations[i])
        }
    }

    // MARK: - Card Construction
    private func buildFeatureCards() {
        // 1. Notifications Card with UISwitch
        let notifCard = createCardView()
        let notifBadge = createBadgeIcon(systemName: "bell.fill", bgColor: UIColor(hex: "#FEF7EC"), iconColor: UIColor(hex: "#FFA000"))
        
        let notifTitle = UILabel()
        notifTitle.text = "Notifications"
        notifTitle.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        notifTitle.textColor = .black
        notifTitle.translatesAutoresizingMaskIntoConstraints = false
        
        notificationSwitch.addTarget(self, action: #selector(notificationToggleChanged(_:)), for: .valueChanged)
        
        let notifContentStack = UIStackView(arrangedSubviews: [notifBadge, notifTitle, notificationSwitch])
        notifContentStack.axis = .horizontal
        notifContentStack.alignment = .center
        notifContentStack.spacing = 12
        notifContentStack.translatesAutoresizingMaskIntoConstraints = false
        
        notifCard.addSubview(notifContentStack)
        notifContentStack.fillSuperview(padding: UIEdgeInsets(top: 10, left: 14, bottom: 10, right: 14))
        
        mainCardsStack.addArrangedSubview(notifCard)

        // 2. Personal Information Section
        let personalHeader = createSectionHeader(title: "Personal Information", editSelector: #selector(personalInfoEditTapped))
        mainCardsStack.addArrangedSubview(personalHeader)
        
        let infoGroupCard = createCardView()
        let infoStack = UIStackView()
        infoStack.axis = .vertical
        infoStack.spacing = 0
        infoStack.translatesAutoresizingMaskIntoConstraints = false
        infoGroupCard.addSubview(infoStack)
        infoStack.fillSuperview()
        
        // Row 1: Email
        let emailRow = createInfoRow(
            icon: "envelope.fill",
            title: "Email",
            valueLabel: emailValueLabel,
            showChevron: false
        )
        infoStack.addArrangedSubview(emailRow)
        infoStack.addArrangedSubview(createSeparator())
        
        // Row 2: Date of Birth
        let dobRow = createInfoRow(
            icon: "calendar",
            title: "Date of Birth",
            valueLabel: dobValueLabel,
            showChevron: false
        )
        let dobTap = UITapGestureRecognizer(target: self, action: #selector(dobRowTapped))
        dobRow.addGestureRecognizer(dobTap)
        infoStack.addArrangedSubview(dobRow)
        infoStack.addArrangedSubview(createSeparator())
        
        // Row 3: Role
        let roleRow = createInfoRow(
            icon: "person.fill",
            title: "Role",
            valueLabel: roleValueLabel,
            showChevron: false
        )
        let roleTap = UITapGestureRecognizer(target: self, action: #selector(roleRowTapped))
        roleRow.addGestureRecognizer(roleTap)
        infoStack.addArrangedSubview(roleRow)
        
        mainCardsStack.addArrangedSubview(infoGroupCard)

        // 3. Child Information Section
        let childHeader = createSectionHeader(title: "Child Information", editSelector: #selector(childInfoEditTapped))
        mainCardsStack.addArrangedSubview(childHeader)
        
        let childGroupCard = createCardView()
        let childStack = UIStackView()
        childStack.axis = .vertical
        childStack.spacing = 0
        childStack.translatesAutoresizingMaskIntoConstraints = false
        childGroupCard.addSubview(childStack)
        childStack.fillSuperview()
        
        // Row 1: Child Name
        let childNameRow = createInfoRow(
            icon: "person.fill",
            title: "Child Name",
            valueLabel: childNameValueLabel,
            showChevron: false
        )
        let childNameTap = UITapGestureRecognizer(target: self, action: #selector(childNameRowTapped))
        childNameRow.addGestureRecognizer(childNameTap)
        childStack.addArrangedSubview(childNameRow)
        childStack.addArrangedSubview(createSeparator())
        
        // Row 2: Child DOB
        let childDobRow = createInfoRow(
            icon: "calendar",
            title: "Date of Birth",
            valueLabel: childDobValueLabel,
            showChevron: false
        )
        let childDobTap = UITapGestureRecognizer(target: self, action: #selector(childDobRowTapped))
        childDobRow.addGestureRecognizer(childDobTap)
        childStack.addArrangedSubview(childDobRow)
        childStack.addArrangedSubview(createSeparator())
        
        // Row 3: Child Gender
        let childGenderRow = createInfoRow(
            icon: "person.circle.fill",
            title: "Gender",
            valueLabel: childGenderValueLabel,
            showChevron: false
        )
        let childGenderTap = UITapGestureRecognizer(target: self, action: #selector(childGenderRowTapped))
        childGenderRow.addGestureRecognizer(childGenderTap)
        childStack.addArrangedSubview(childGenderRow)
        
        mainCardsStack.addArrangedSubview(childGroupCard)

        // 4. Preferences Section
        let prefHeader = createSectionHeader(title: "Preferences")
        mainCardsStack.addArrangedSubview(prefHeader)
        
        let prefCard = createCardView()
        let langRow = createInfoRow(
            icon: "globe",
            title: "Language",
            valueLabel: languageValueLabel,
            showChevron: false
        )
        
        prefCard.addSubview(langRow)
        langRow.fillSuperview()
        
        mainCardsStack.addArrangedSubview(prefCard)

        // 5. Log Out Card
        let logoutCard = createCardView()
        let logoutBadge = createBadgeIcon(systemName: "arrow.right.to.line", bgColor: UIColor(hex: "#FCE8E6"), iconColor: AppTheme.danger)
        
        let logoutStack = UIStackView()
        logoutStack.axis = .vertical
        logoutStack.alignment = .leading
        logoutStack.spacing = 2
        
        let logoutTitle = UILabel()
        logoutTitle.text = "Log Out"
        logoutTitle.font = UIFont.systemFont(ofSize: 14, weight: .bold)
        logoutTitle.textColor = AppTheme.danger
        
       // let logoutSubtitle = UILabel()
        //logoutSubtitle.text = "Sign out from your account"
       // logoutSubtitle.font = UIFont.systemFont(ofSize: 12, weight: .regular)
       // logoutSubtitle.textColor = .secondaryLabel
        
        logoutStack.addArrangedSubview(logoutTitle)
        //logoutStack.addArrangedSubview(logoutSubtitle)
        
        let logoutChevron = UIImageView(image: UIImage(systemName: "chevron.right"))
        logoutChevron.tintColor = .systemGray4
        logoutChevron.contentMode = .scaleAspectFit
        
        let logoutContentStack = UIStackView(arrangedSubviews: [logoutBadge, logoutStack, logoutChevron])
        logoutContentStack.axis = .horizontal
        logoutContentStack.alignment = .center
        logoutContentStack.spacing = 12
        logoutContentStack.translatesAutoresizingMaskIntoConstraints = false
        
        logoutCard.addSubview(logoutContentStack)
        logoutContentStack.fillSuperview(padding: UIEdgeInsets(top: 10, left: 14, bottom: 10, right: 14))
        
        let logoutTap = UITapGestureRecognizer(target: self, action: #selector(logoutCardTapped))
        logoutCard.addGestureRecognizer(logoutTap)
        
        mainCardsStack.addArrangedSubview(logoutCard)
    }

    // MARK: - Helpers
    private func createCardView() -> UIView {
        let view = UIView()
        view.backgroundColor = AppTheme.cardBackground
        view.layer.cornerRadius = 14
        view.isUserInteractionEnabled = true
        
        // Premium Fine Border
        view.layer.borderColor = AppTheme.cardBorder.cgColor
        view.layer.borderWidth = 1.0
        
        // Shadow matching mockup aesthetic
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.04
        view.layer.shadowOffset = CGSize(width: 0, height: 4)
        view.layer.shadowRadius = 10
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }

    private func createBadgeIcon(systemName: String, bgColor: UIColor, iconColor: UIColor) -> UIView {
        let container = UIView()
        container.backgroundColor = bgColor
        container.layer.cornerRadius = 17
        container.translatesAutoresizingMaskIntoConstraints = false
        
        let iv = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 13, weight: .semibold)
        iv.image = UIImage(systemName: systemName, withConfiguration: config)
        iv.tintColor = iconColor
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(iv)
        
        NSLayoutConstraint.activate([
            container.widthAnchor.constraint(equalToConstant: 34),
            container.heightAnchor.constraint(equalToConstant: 34),
            iv.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            iv.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            iv.widthAnchor.constraint(equalToConstant: 18),
            iv.heightAnchor.constraint(equalToConstant: 18)
        ])
        
        return container
    }

    private func createSectionHeader(title: String, editSelector: Selector? = nil) -> UIView {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        
        let label = UILabel()
        label.text = title
        label.font = UIFont.systemFont(ofSize: 13, weight: .bold)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        
        var constraints = [
            view.heightAnchor.constraint(equalToConstant: 24),
            label.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ]
        
        if let editSelector = editSelector {
            let editButton = UIButton(type: .system)
            editButton.setTitle("Edit", for: .normal)
            editButton.titleLabel?.font = UIFont.systemFont(ofSize: 13, weight: .bold)
            editButton.tintColor = .systemGray
            editButton.addTarget(self, action: editSelector, for: .touchUpInside)
            editButton.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(editButton)
            
            constraints.append(contentsOf: [
                editButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4),
                editButton.centerYAnchor.constraint(equalTo: view.centerYAnchor),
                label.trailingAnchor.constraint(lessThanOrEqualTo: editButton.leadingAnchor, constant: -10)
            ])
        }
        
        NSLayoutConstraint.activate(constraints)
        return view
    }

    private func createInfoRow(icon: String, title: String, valueLabel: UILabel, showChevron: Bool) -> UIView {
        let container = UIView()
        container.isUserInteractionEnabled = true
        container.translatesAutoresizingMaskIntoConstraints = false
        
        let badge = createBadgeIcon(systemName: icon, bgColor: AppTheme.softGreenBackground, iconColor: AppTheme.darkGreen)
        
        let titleLbl = UILabel()
        titleLbl.text = title
        titleLbl.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        titleLbl.textColor = .black
        titleLbl.translatesAutoresizingMaskIntoConstraints = false
        
        valueLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        valueLabel.textColor = .secondaryLabel
        valueLabel.textAlignment = .right
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let stack = UIStackView(arrangedSubviews: [badge, titleLbl, valueLabel])
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(stack)
        
        var stackConstraints = [
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 8),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -8),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 14)
        ]
        
        if showChevron {
            let chevron = UIImageView(image: UIImage(systemName: "chevron.right"))
            chevron.tintColor = .systemGray4
            chevron.contentMode = .scaleAspectFit
            chevron.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview(chevron)
            
            stackConstraints.append(stack.trailingAnchor.constraint(equalTo: chevron.leadingAnchor, constant: -10))
            
            NSLayoutConstraint.activate([
                chevron.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -14),
                chevron.centerYAnchor.constraint(equalTo: container.centerYAnchor),
                chevron.widthAnchor.constraint(equalToConstant: 10),
                chevron.heightAnchor.constraint(equalToConstant: 16)
            ])
        } else {
            stackConstraints.append(stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -14))
        }
        
        NSLayoutConstraint.activate(stackConstraints)
        return container
    }

    private func createSeparator() -> UIView {
        let sep = UIView()
        sep.backgroundColor = UIColor.systemGray6
        sep.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            sep.heightAnchor.constraint(equalToConstant: 1.0)
        ])
        return sep
    }

    // MARK: - Actions & Refreshes
    private func setupActions() {
        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
        editAvatarButton.addTarget(self, action: #selector(editProfileButtonTapped), for: .touchUpInside)
        
        // Allow tap on name directly to edit
        let nameTap = UITapGestureRecognizer(target: self, action: #selector(editNameTapped))
        nameLabel.isUserInteractionEnabled = true
        nameLabel.addGestureRecognizer(nameTap)
        
        // Allow tap on age directly to edit
        let ageTap = UITapGestureRecognizer(target: self, action: #selector(dobRowTapped))
        ageStack.isUserInteractionEnabled = true
        ageStack.addGestureRecognizer(ageTap)
        
        // Allow tap on avatarCircle directly to trigger photo flow
        let avatarTap = UITapGestureRecognizer(target: self, action: #selector(editAvatarTapped))
        avatarCircle.isUserInteractionEnabled = true
        avatarCircle.addGestureRecognizer(avatarTap)
    }

    // MARK: - Avatar Image Persistence
    private func getAvatarImagePath() -> URL {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        return paths[0].appendingPathComponent("profile_avatar.png")
    }
    
    private func saveAvatarImage(_ image: UIImage) {
        if let data = image.jpegData(compressionQuality: 0.8) {
            try? data.write(to: getAvatarImagePath())
        }
    }
    
    private func loadAvatarImage() -> UIImage? {
        let path = getAvatarImagePath().path
        if FileManager.default.fileExists(atPath: path) {
            return UIImage(contentsOfFile: path)
        }
        return nil
    }

    func refreshUI() {
        // Fetch the fresh model from DB
        self.profile = DatabaseManager.shared.currentUserProfile()
        
        guard let profile = self.profile else { return }
        
        // 1. Name & Initials / Avatar Image
        nameLabel.text = profile.name.isEmpty ? "Parent" : profile.name
        
        if let customAvatar = loadAvatarImage() {
            avatarImageView.image = customAvatar
            avatarImageView.isHidden = false
            avatarLabel.isHidden = true
        } else {
            avatarImageView.isHidden = true
            avatarLabel.isHidden = false
            
            let parts = profile.name.split(separator: " ")
            if parts.isEmpty {
                avatarLabel.text = "P"
            } else {
                let initials = parts.prefix(2).compactMap { $0.first }.map { String($0) }.joined()
                avatarLabel.text = initials.uppercased()
            }
        }
        
        // 2. Role Badge
        let roleStr = profile.role
        roleBadgeLabel.text = roleStr
        
        let config = UIImage.SymbolConfiguration(pointSize: 10, weight: .semibold)
        roleBadgeIcon.image = UIImage(systemName: "person.fill", withConfiguration: config)
        
        // Dynamic tinting and backgrounds depending on the role
        if roleStr.lowercased() == "father" {
            roleBadgeIcon.tintColor = .systemBlue
            roleBadgeContainer.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.08)
            roleBadgeLabel.textColor = .systemBlue
        } else {
            roleBadgeIcon.tintColor = AppTheme.primaryGreen
            roleBadgeContainer.backgroundColor = AppTheme.softGreenBackground
            roleBadgeLabel.textColor = AppTheme.darkGreen
        }
        
        // 3. DOB / Age
        if let dob = profile.dateOfBirth {
            let formatter = DateFormatter()
            formatter.dateFormat = "d MMMM yyyy"
            dobValueLabel.text = formatter.string(from: dob)
            
            let ageComp = Calendar.current.dateComponents([.year], from: dob, to: Date())
            if let years = ageComp.year {
                ageLabel.text = "\(years) years"
            } else {
                ageLabel.text = "32 years"
            }
        } else {
            dobValueLabel.text = "15 May 1992"
            ageLabel.text = "32 years"
        }
        
        // 4. Child Details Card
        childNameValueLabel.text = profile.childName.isEmpty ? "Not set" : profile.childName
        
        if let childDob = profile.childDateOfBirth {
            let formatter = DateFormatter()
            formatter.dateFormat = "d MMMM yyyy"
            childDobValueLabel.text = formatter.string(from: childDob)
        } else {
            childDobValueLabel.text = "Not set"
        }
        
        childGenderValueLabel.text = profile.childGender.isEmpty ? "Not set" : profile.childGender.capitalized
        
        let cCount = profile.childrenCount
        childCountValueLabel.text = "\(cCount) \(cCount == 1 ? "Child" : "Children")"
        
        // 5. Rest of labels
        emailValueLabel.text = profile.email.isEmpty ? "priyasharma@gmail.com" : profile.email
        roleValueLabel.text = roleStr
        languageValueLabel.text = "English"
        
        // 6. Notifications Switch state
        notificationSwitch.isOn = UserDefaults.standard.bool(forKey: "habitHarmony.notificationsEnabled")
    }

    private func updateGender(_ gender: String) {
        guard let profile = self.profile else { return }
        
        _ = DatabaseManager.shared.updateUserProfile(
            email: profile.email,
            name: profile.name,
            dob: profile.dateOfBirth,
            gender: gender,
            childName: profile.childName,
            childDob: profile.childDateOfBirth,
            childGender: profile.childGender,
            childrenCount: profile.childrenCount,
            language: profile.language
        )
        refreshUI()
    }

    // MARK: - Handlers
    @objc private func backButtonTapped() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func notificationBellTapped() {
        showNotificationSettingsAlert()
    }

    @objc private func notificationToggleChanged(_ sender: UISwitch) {
        UserDefaults.standard.set(sender.isOn, forKey: "habitHarmony.notificationsEnabled")
        if sender.isOn {
            showNotificationSettingsAlert()
        }
    }

    private func showNotificationSettingsAlert() {
        let popup = CompactPopupView(
            title: "Notifications",
            options: ["Awesome!"],
            message: "You've successfully enabled daily morning and evening reminders."
        ) { _ in }
        popup.show(in: self.view)
    }

    @objc private func personalInfoEditTapped() {
        let popup = CompactPopupView(
            title: "Personal Profile",
            options: ["Name", "Date of Birth", "Parenting Role", "Cancel"]
        ) { [weak self] index in
            switch index {
            case 0: self?.editNameTapped()
            case 1: self?.dobRowTapped()
            case 2: self?.roleRowTapped()
            default: break
            }
        }
        popup.show(in: self.view)
    }

    @objc private func childInfoEditTapped() {
        let popup = CompactPopupView(
            title: "Child Profile",
            options: ["Name", "Date of Birth", "Gender", "Cancel"]
        ) { [weak self] index in
            switch index {
            case 0: self?.childNameRowTapped()
            case 1: self?.childDobRowTapped()
            case 2: self?.childGenderRowTapped()
            default: break
            }
        }
        popup.show(in: self.view)
    }

    @objc private func editProfileButtonTapped() {
        let popup = CompactPopupView(
            title: "Edit Profile",
            options: ["Edit Name", "Edit Date of Birth", "Change Profile Picture", "Cancel"]
        ) { [weak self] index in
            switch index {
            case 0: self?.editNameTapped()
            case 1: self?.dobRowTapped()
            case 2: self?.editAvatarTapped()
            default: break
            }
        }
        popup.show(in: self.view)
    }

    @objc private func editAvatarTapped() {
        let cameraVC = ProfileCameraViewController()
        cameraVC.delegate = self
        cameraVC.modalPresentationStyle = .fullScreen
        present(cameraVC, animated: true)
    }

    @objc private func editNameTapped() {
        let popup = CompactInputPopupView(
            title: "Edit Name",
            placeholder: "Full Name",
            initialValue: self.profile?.name
        ) { [weak self] newName in
            guard let self = self, let profile = self.profile, let newName = newName, !newName.isEmpty else { return }
            _ = DatabaseManager.shared.updateUserProfile(
                email: profile.email,
                name: newName,
                dob: profile.dateOfBirth,
                gender: profile.gender,
                childName: profile.childName,
                childDob: profile.childDateOfBirth,
                childGender: profile.childGender,
                childrenCount: profile.childrenCount,
                language: profile.language
            )
            self.refreshUI()
        }
        popup.show(in: self.view)
    }

    @objc private func childNameRowTapped() {
        let popup = CompactInputPopupView(
            title: "Child Name",
            placeholder: "Child's Name",
            initialValue: self.profile?.childName
        ) { [weak self] newName in
            guard let self = self, let profile = self.profile, let newName = newName else { return }
            _ = DatabaseManager.shared.updateUserProfile(
                email: profile.email,
                name: profile.name,
                dob: profile.dateOfBirth,
                gender: profile.gender,
                childName: newName,
                childDob: profile.childDateOfBirth,
                childGender: profile.childGender,
                childrenCount: profile.childrenCount,
                language: profile.language
            )
            self.refreshUI()
        }
        popup.show(in: self.view)
    }

    @objc private func childDobRowTapped() {
        let popup = CompactDatePickerPopupView(
            title: "Child DOB",
            initialDate: self.profile?.childDateOfBirth
        ) { [weak self] date in
            guard let self = self, let profile = self.profile, let date = date else { return }
            _ = DatabaseManager.shared.updateUserProfile(
                email: profile.email,
                name: profile.name,
                dob: profile.dateOfBirth,
                gender: profile.gender,
                childName: profile.childName,
                childDob: date,
                childGender: profile.childGender,
                childrenCount: profile.childrenCount,
                language: profile.language
            )
            self.refreshUI()
        }
        popup.show(in: self.view)
    }

    @objc private func childGenderRowTapped() {
        let popup = CompactPopupView(
            title: "Child's Gender",
            options: ["Boy", "Girl", "Other", "Cancel"]
        ) { [weak self] index in
            switch index {
            case 0: self?.updateChildGender("Boy")
            case 1: self?.updateChildGender("Girl")
            case 2: self?.updateChildGender("Other")
            default: break
            }
        }
        popup.show(in: self.view)
    }

    private func updateChildGender(_ gender: String) {
        guard let profile = self.profile else { return }
        
        _ = DatabaseManager.shared.updateUserProfile(
            email: profile.email,
            name: profile.name,
            dob: profile.dateOfBirth,
            gender: profile.gender,
            childName: profile.childName,
            childDob: profile.childDateOfBirth,
            childGender: gender,
            childrenCount: profile.childrenCount,
            language: profile.language
        )
        refreshUI()
    }

    @objc private func childCountRowTapped() {
        let popup = CompactInputPopupView(
            title: "Children Count",
            placeholder: "Children Count",
            initialValue: "\(self.profile?.childrenCount ?? 1)"
        ) { [weak self] countStr in
            guard let self = self, let profile = self.profile, let countStr = countStr, let count = Int(countStr) else { return }
            _ = DatabaseManager.shared.updateUserProfile(
                email: profile.email,
                name: profile.name,
                dob: profile.dateOfBirth,
                gender: profile.gender,
                childName: profile.childName,
                childDob: profile.childDateOfBirth,
                childGender: profile.childGender,
                childrenCount: count,
                language: profile.language
            )
            self.refreshUI()
        }
        popup.show(in: self.view)
    }

    @objc private func dobRowTapped() {
        let popup = CompactDatePickerPopupView(
            title: "Date of Birth",
            initialDate: self.profile?.dateOfBirth
        ) { [weak self] date in
            guard let self = self, let profile = self.profile, let date = date else { return }
            _ = DatabaseManager.shared.updateUserProfile(
                email: profile.email,
                name: profile.name,
                dob: date,
                gender: profile.gender,
                childName: profile.childName,
                childDob: profile.childDateOfBirth,
                childGender: profile.childGender,
                childrenCount: profile.childrenCount,
                language: profile.language
            )
            self.refreshUI()
        }
        popup.show(in: self.view)
    }

    @objc private func roleRowTapped() {
        let popup = CompactPopupView(
            title: "Parenting Role",
            options: ["Mother", "Father", "Other / Guardian", "Cancel"]
        ) { [weak self] index in
            switch index {
            case 0: self?.updateGender("Mother")
            case 1: self?.updateGender("Father")
            case 2: self?.updateGender("Guardian")
            default: break
            }
        }
        popup.show(in: self.view)
    }

    @objc private func languageRowTapped() {
        let popup = CompactPopupView(
            title: "Select Language",
            options: ["English", "Spanish", "French", "German", "Hindi", "Cancel"]
        ) { [weak self] index in
            guard let self = self, let profile = self.profile, index < 5 else { return }
            let languages = ["English", "Spanish", "French", "German", "Hindi"]
            let lang = languages[index]
            
            _ = DatabaseManager.shared.updateUserProfile(
                email: profile.email,
                name: profile.name,
                dob: profile.dateOfBirth,
                gender: profile.gender,
                childName: profile.childName,
                childDob: profile.childDateOfBirth,
                childGender: profile.childGender,
                childrenCount: profile.childrenCount,
                language: lang
            )
            self.refreshUI()
        }
        popup.show(in: self.view)
    }

    @objc private func logoutCardTapped() {
        let popup = CompactPopupView(
            title: "Log Out?",
            options: ["Log Out", "Cancel"]
        ) { [weak self] index in
            if index == 0 {
                DatabaseManager.shared.clearCurrentUser()
                
                guard let window = self?.view.window else { return }
                let storyboard = UIStoryboard(name: "LoginScreens", bundle: nil)
                let loginNav = storyboard.instantiateViewController(withIdentifier: "LoginNavVC")
                
                UIView.transition(with: window, duration: 0.35, options: .transitionCrossDissolve, animations: {
                    window.rootViewController = loginNav
                }, completion: nil)
            }
        }
        popup.show(in: self.view)
    }
}

// MARK: - Auto Layout helper
private extension UIView {
    func fillSuperview(padding: UIEdgeInsets = .zero) {
        guard let superview = self.superview else { return }
        NSLayoutConstraint.activate([
            self.topAnchor.constraint(equalTo: superview.topAnchor, constant: padding.top),
            self.bottomAnchor.constraint(equalTo: superview.bottomAnchor, constant: -padding.bottom),
            self.leadingAnchor.constraint(equalTo: superview.leadingAnchor, constant: padding.left),
            self.trailingAnchor.constraint(equalTo: superview.trailingAnchor, constant: -padding.right)
        ])
    }
}

// MARK: - Premium Custom Compact Popups
private class CompactPopupView: UIView {
    private let container = UIView()
    private let blurEffectView = UIVisualEffectView(effect: UIBlurEffect(style: .systemMaterial))
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let stackView = UIStackView()
    private var completion: ((Int) -> Void)?
    
    private let popupButtonColor = UIColor(white: 0.0, alpha: 0.07)
    
    init(title: String, options: [String], message: String? = nil, completion: @escaping (Int) -> Void) {
        super.init(frame: .zero)
        self.completion = completion
        setup(title: title, message: message, options: options)
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    private func setup(title: String, message: String?, options: [String]) {
        self.backgroundColor = UIColor.black.withAlphaComponent(0.35)
        
        container.backgroundColor = .clear
        container.layer.cornerRadius = 30
        container.layer.shadowColor = UIColor.black.cgColor
        container.layer.shadowOpacity = 0.12
        container.layer.shadowOffset = CGSize(width: 0, height: 10)
        container.layer.shadowRadius = 20
        container.translatesAutoresizingMaskIntoConstraints = false
        addSubview(container)
        
        blurEffectView.layer.cornerRadius = 30
        blurEffectView.clipsToBounds = true
        blurEffectView.layer.borderColor = UIColor.white.withAlphaComponent(0.45).cgColor
        blurEffectView.layer.borderWidth = 0.5
        blurEffectView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(blurEffectView)
        
        let contentView = blurEffectView.contentView
        
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = .black
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let headerStack = UIStackView(arrangedSubviews: [titleLabel])
        headerStack.axis = .vertical
        headerStack.spacing = 8
        headerStack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(headerStack)
        
        if let message = message, !message.isEmpty {
            descriptionLabel.text = message
            descriptionLabel.font = UIFont.systemFont(ofSize: 13, weight: .regular)
            descriptionLabel.textColor = UIColor.black.withAlphaComponent(0.6)
            descriptionLabel.textAlignment = .center
            descriptionLabel.numberOfLines = 0
            descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
            headerStack.addArrangedSubview(descriptionLabel)
        }
        
        stackView.axis = .vertical
        stackView.spacing = 10
        stackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            container.centerXAnchor.constraint(equalTo: centerXAnchor),
            container.centerYAnchor.constraint(equalTo: centerYAnchor),
            container.widthAnchor.constraint(equalToConstant: 290),
            
            blurEffectView.topAnchor.constraint(equalTo: container.topAnchor),
            blurEffectView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            blurEffectView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            blurEffectView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            
            headerStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 24),
            headerStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            headerStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            stackView.topAnchor.constraint(equalTo: headerStack.bottomAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24)
        ])
        
        for (index, option) in options.enumerated() {
            let button = UIButton(type: .custom)
            button.setTitle(option, for: .normal)
            button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
            button.backgroundColor = popupButtonColor
            
            if option.lowercased().contains("log out") || option.lowercased().contains("delete") || option.lowercased().contains("remove") {
                button.setTitleColor(.systemRed, for: .normal)
            } else {
                button.setTitleColor(.black, for: .normal)
            }
            
            button.layer.cornerRadius = 23
            button.tag = index
            button.translatesAutoresizingMaskIntoConstraints = false
            button.heightAnchor.constraint(equalToConstant: 46).isActive = true
            button.addTarget(self, action: #selector(buttonTapped(_:)), for: .touchUpInside)
            stackView.addArrangedSubview(button)
        }
    }
    
    @objc private func buttonTapped(_ sender: UIButton) {
        UIView.animate(withDuration: 0.2, animations: {
            self.alpha = 0
        }) { _ in
            self.completion?(sender.tag)
            self.removeFromSuperview()
        }
    }
    
    func show(in view: UIView) {
        self.frame = view.bounds
        self.alpha = 0
        view.addSubview(self)
        UIView.animate(withDuration: 0.2) {
            self.alpha = 1
        }
    }
}

private class CompactInputPopupView: UIView {
    private let container = UIView()
    private let blurEffectView = UIVisualEffectView(effect: UIBlurEffect(style: .systemMaterial))
    private let titleLabel = UILabel()
    private let textField = UITextField()
    private let buttonsStack = UIStackView()
    private var completion: ((String?) -> Void)?
    
    private let popupButtonColor = UIColor(white: 0.0, alpha: 0.07)
    
    init(title: String, placeholder: String, initialValue: String?, completion: @escaping (String?) -> Void) {
        super.init(frame: .zero)
        self.completion = completion
        setup(title: title, placeholder: placeholder, initialValue: initialValue)
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    private func setup(title: String, placeholder: String, initialValue: String?) {
        self.backgroundColor = UIColor.black.withAlphaComponent(0.35)
        
        container.backgroundColor = .clear
        container.layer.cornerRadius = 30
        container.layer.shadowColor = UIColor.black.cgColor
        container.layer.shadowOpacity = 0.12
        container.layer.shadowOffset = CGSize(width: 0, height: 10)
        container.layer.shadowRadius = 20
        container.translatesAutoresizingMaskIntoConstraints = false
        addSubview(container)
        
        blurEffectView.layer.cornerRadius = 30
        blurEffectView.clipsToBounds = true
        blurEffectView.layer.borderColor = UIColor.white.withAlphaComponent(0.45).cgColor
        blurEffectView.layer.borderWidth = 0.5
        blurEffectView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(blurEffectView)
        
        let contentView = blurEffectView.contentView
        
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = .black
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(titleLabel)
        
        textField.placeholder = placeholder
        textField.text = initialValue
        textField.textColor = .black
        textField.font = UIFont.systemFont(ofSize: 15)
        textField.borderStyle = .none
        textField.backgroundColor = popupButtonColor
        textField.layer.cornerRadius = 22
        textField.clipsToBounds = true
        
        // Add left padding to textfield
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 44))
        textField.leftView = paddingView
        textField.leftViewMode = .always
        textField.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(textField)
        
        buttonsStack.axis = .horizontal
        buttonsStack.spacing = 10
        buttonsStack.distribution = .fillEqually
        buttonsStack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(buttonsStack)
        
        NSLayoutConstraint.activate([
            container.centerXAnchor.constraint(equalTo: centerXAnchor),
            container.centerYAnchor.constraint(equalTo: centerYAnchor),
            container.widthAnchor.constraint(equalToConstant: 290),
            
            blurEffectView.topAnchor.constraint(equalTo: container.topAnchor),
            blurEffectView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            blurEffectView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            blurEffectView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 24),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            textField.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 18),
            textField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            textField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            textField.heightAnchor.constraint(equalToConstant: 44),
            
            buttonsStack.topAnchor.constraint(equalTo: textField.bottomAnchor, constant: 20),
            buttonsStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            buttonsStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            buttonsStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24),
            buttonsStack.heightAnchor.constraint(equalToConstant: 46)
        ])
        
        let cancelBtn = UIButton(type: .custom)
        cancelBtn.setTitle("Cancel", for: .normal)
        cancelBtn.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        cancelBtn.setTitleColor(.black, for: .normal)
        cancelBtn.backgroundColor = popupButtonColor
        cancelBtn.layer.cornerRadius = 23
        cancelBtn.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        buttonsStack.addArrangedSubview(cancelBtn)
        
        let saveBtn = UIButton(type: .custom)
        saveBtn.setTitle("Save", for: .normal)
        saveBtn.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        saveBtn.setTitleColor(.black, for: .normal)
        saveBtn.backgroundColor = popupButtonColor
        saveBtn.layer.cornerRadius = 23
        saveBtn.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        buttonsStack.addArrangedSubview(saveBtn)
        
        // Auto focus
        textField.becomeFirstResponder()
    }
    
    @objc private func cancelTapped() {
        dismiss(value: nil)
    }
    
    @objc private func saveTapped() {
        dismiss(value: textField.text?.trimmingCharacters(in: .whitespacesAndNewlines))
    }
    
    private func dismiss(value: String?) {
        textField.resignFirstResponder()
        UIView.animate(withDuration: 0.2, animations: {
            self.alpha = 0
        }) { _ in
            self.completion?(value)
            self.removeFromSuperview()
        }
    }
    
    func show(in view: UIView) {
        self.frame = view.bounds
        self.alpha = 0
        view.addSubview(self)
        UIView.animate(withDuration: 0.2) {
            self.alpha = 1
        }
    }
}

private class CompactDatePickerPopupView: UIView {
    private let container = UIView()
    private let blurEffectView = UIVisualEffectView(effect: UIBlurEffect(style: .systemMaterial))
    private let titleLabel = UILabel()
    private let datePicker = UIDatePicker()
    private let buttonsStack = UIStackView()
    private var completion: ((Date?) -> Void)?
    
    private let popupButtonColor = UIColor(white: 0.0, alpha: 0.07)
    
    init(title: String, initialDate: Date?, completion: @escaping (Date?) -> Void) {
        super.init(frame: .zero)
        self.completion = completion
        setup(title: title, initialDate: initialDate)
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    private func setup(title: String, initialDate: Date?) {
        self.backgroundColor = UIColor.black.withAlphaComponent(0.35)
        
        container.backgroundColor = .clear
        container.layer.cornerRadius = 30
        container.layer.shadowColor = UIColor.black.cgColor
        container.layer.shadowOpacity = 0.12
        container.layer.shadowOffset = CGSize(width: 0, height: 10)
        container.layer.shadowRadius = 20
        container.translatesAutoresizingMaskIntoConstraints = false
        addSubview(container)
        
        blurEffectView.layer.cornerRadius = 30
        blurEffectView.clipsToBounds = true
        blurEffectView.layer.borderColor = UIColor.white.withAlphaComponent(0.45).cgColor
        blurEffectView.layer.borderWidth = 0.5
        blurEffectView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(blurEffectView)
        
        let contentView = blurEffectView.contentView
        
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = .black
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(titleLabel)
        
        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .compact
        datePicker.maximumDate = Date()
        if let initialDate = initialDate {
            datePicker.date = initialDate
        }
        datePicker.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(datePicker)
        
        buttonsStack.axis = .horizontal
        buttonsStack.spacing = 10
        buttonsStack.distribution = .fillEqually
        buttonsStack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(buttonsStack)
        
        NSLayoutConstraint.activate([
            container.centerXAnchor.constraint(equalTo: centerXAnchor),
            container.centerYAnchor.constraint(equalTo: centerYAnchor),
            container.widthAnchor.constraint(equalToConstant: 290),
            
            blurEffectView.topAnchor.constraint(equalTo: container.topAnchor),
            blurEffectView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            blurEffectView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            blurEffectView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 24),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            datePicker.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 18),
            datePicker.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            
            buttonsStack.topAnchor.constraint(equalTo: datePicker.bottomAnchor, constant: 20),
            buttonsStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            buttonsStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            buttonsStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24),
            buttonsStack.heightAnchor.constraint(equalToConstant: 46)
        ])
        
        let cancelBtn = UIButton(type: .custom)
        cancelBtn.setTitle("Cancel", for: .normal)
        cancelBtn.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        cancelBtn.setTitleColor(.black, for: .normal)
        cancelBtn.backgroundColor = popupButtonColor
        cancelBtn.layer.cornerRadius = 23
        cancelBtn.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        buttonsStack.addArrangedSubview(cancelBtn)
        
        let saveBtn = UIButton(type: .custom)
        saveBtn.setTitle("Save", for: .normal)
        saveBtn.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        saveBtn.setTitleColor(.black, for: .normal)
        saveBtn.backgroundColor = popupButtonColor
        saveBtn.layer.cornerRadius = 23
        saveBtn.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        buttonsStack.addArrangedSubview(saveBtn)
    }
    
    @objc private func cancelTapped() {
        dismiss(value: nil)
    }
    
    @objc private func saveTapped() {
        dismiss(value: datePicker.date)
    }
    
    private func dismiss(value: Date?) {
        UIView.animate(withDuration: 0.2, animations: {
            self.alpha = 0
        }) { _ in
            self.completion?(value)
            self.removeFromSuperview()
        }
    }
    
    func show(in view: UIView) {
        self.frame = view.bounds
        self.alpha = 0
        view.addSubview(self)
        UIView.animate(withDuration: 0.2) {
            self.alpha = 1
        }
    }
}

// MARK: - ProfileCameraViewControllerDelegate
extension ProfileViewController: ProfileCameraViewControllerDelegate {
    func cameraViewController(_ picker: ProfileCameraViewController, didSelectImage image: UIImage) {
        self.saveAvatarImage(image)
        self.refreshUI()
    }
}
