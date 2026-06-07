//
//  HabitsScheduledViewController.swift
//  Habit Building App
//

import UIKit

class HabitsScheduledViewController: UIViewController {

    var scheduledHabits: [HabitList] = []
    var scheduledDateRangeText: String?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppTheme.background
        setupUI()
    }
    
    private func setupUI() {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        let contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        // Success Header
        let checkContainer = UIView()
        checkContainer.backgroundColor = AppTheme.softGreenBackground
        checkContainer.layer.cornerRadius = 40
        checkContainer.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(checkContainer)
        
        let checkImage = UIImageView(image: UIImage(systemName: "checkmark"))
        checkImage.tintColor = AppTheme.primaryGreen
        checkImage.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 32, weight: .bold)
        checkImage.translatesAutoresizingMaskIntoConstraints = false
        checkContainer.addSubview(checkImage)
        
        let titleStack = UIStackView()
        titleStack.axis = .horizontal
        titleStack.spacing = 8
        titleStack.alignment = .center
        titleStack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(titleStack)
        
        let titleLabel = UILabel()
        titleLabel.text = "All Set!"
        titleLabel.font = .systemFont(ofSize: 28, weight: .bold)
        titleStack.addArrangedSubview(titleLabel)
        
        let questionIcon = UIImageView(image: UIImage(systemName: "questionmark.square"))
        questionIcon.tintColor = .label
        questionIcon.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            questionIcon.widthAnchor.constraint(equalToConstant: 24),
            questionIcon.heightAnchor.constraint(equalToConstant: 24)
        ])
        titleStack.addArrangedSubview(questionIcon)
        
        let subtitleLabel = UILabel()
        if let scheduledDateRangeText {
            subtitleLabel.text = "\(scheduledHabits.count) habits scheduled\n\(scheduledDateRangeText)"
        } else {
            subtitleLabel.text = "\(scheduledHabits.count) habits scheduled"
        }
        subtitleLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 2
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(subtitleLabel)
        
        // Habits Stack
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stackView)
        
        for habit in scheduledHabits {
            stackView.addArrangedSubview(createHabitCard(for: habit))
        }
        
        // Footer View
        let footerView = UIView()
        footerView.backgroundColor = AppTheme.softGreenBackground
        footerView.layer.cornerRadius = 16
        footerView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(footerView)
        
        let footerTitle = UILabel()
        footerTitle.text = "You can change this anytime"
        footerTitle.font = .systemFont(ofSize: 15, weight: .semibold)
        footerTitle.translatesAutoresizingMaskIntoConstraints = false
        footerView.addSubview(footerTitle)
        
        let footerSub = UILabel()
        footerSub.text = "Go to any habit to adjust its schedule individually."
        footerSub.font = .systemFont(ofSize: 13, weight: .regular)
        footerSub.textColor = .secondaryLabel
        footerSub.numberOfLines = 0
        footerSub.translatesAutoresizingMaskIntoConstraints = false
        footerView.addSubview(footerSub)
        
        let gotItButton = UIButton(type: .system)
        gotItButton.setTitle("Got it", for: .normal)
        gotItButton.setTitleColor(AppTheme.darkGreen, for: .normal)
        gotItButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        gotItButton.layer.borderWidth = 1
        gotItButton.layer.borderColor = AppTheme.darkGreen.cgColor
        gotItButton.layer.cornerRadius = 12
        gotItButton.translatesAutoresizingMaskIntoConstraints = false
        gotItButton.addTarget(self, action: #selector(gotItTapped), for: .touchUpInside)
        footerView.addSubview(gotItButton)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            checkContainer.topAnchor.constraint(equalTo: contentView.safeAreaLayoutGuide.topAnchor, constant: 40),
            checkContainer.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            checkContainer.widthAnchor.constraint(equalToConstant: 80),
            checkContainer.heightAnchor.constraint(equalToConstant: 80),
            
            checkImage.centerXAnchor.constraint(equalTo: checkContainer.centerXAnchor),
            checkImage.centerYAnchor.constraint(equalTo: checkContainer.centerYAnchor),
            
            titleStack.topAnchor.constraint(equalTo: checkContainer.bottomAnchor, constant: 24),
            titleStack.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleStack.bottomAnchor, constant: 16),
            subtitleLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            stackView.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 32),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            footerView.topAnchor.constraint(equalTo: stackView.bottomAnchor, constant: 40),
            footerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            footerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            footerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40),
            
            footerTitle.topAnchor.constraint(equalTo: footerView.topAnchor, constant: 20),
            footerTitle.leadingAnchor.constraint(equalTo: footerView.leadingAnchor, constant: 20),
            footerTitle.trailingAnchor.constraint(equalTo: footerView.trailingAnchor, constant: -20),
            
            footerSub.topAnchor.constraint(equalTo: footerTitle.bottomAnchor, constant: 8),
            footerSub.leadingAnchor.constraint(equalTo: footerView.leadingAnchor, constant: 20),
            footerSub.trailingAnchor.constraint(equalTo: footerView.trailingAnchor, constant: -20),
            
            gotItButton.topAnchor.constraint(equalTo: footerSub.bottomAnchor, constant: 20),
            gotItButton.leadingAnchor.constraint(equalTo: footerView.leadingAnchor, constant: 20),
            gotItButton.trailingAnchor.constraint(equalTo: footerView.trailingAnchor, constant: -20),
            gotItButton.heightAnchor.constraint(equalToConstant: 44),
            gotItButton.bottomAnchor.constraint(equalTo: footerView.bottomAnchor, constant: -20)
        ])
    }
    
    private func createHabitCard(for habit: HabitList) -> UIView {
        let card = UIView()
        card.backgroundColor = .systemBackground
        card.layer.cornerRadius = 16
        card.layer.shadowColor = UIColor.black.cgColor
        card.layer.shadowOpacity = 0.05
        card.layer.shadowOffset = CGSize(width: 0, height: 2)
        card.layer.shadowRadius = 8
        card.translatesAutoresizingMaskIntoConstraints = false
        
        let iconBg = UIView()
        iconBg.backgroundColor = UIColor(hex: "#EBF5FB")
        iconBg.layer.cornerRadius = 12
        iconBg.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(iconBg)
        
        let icon = UIImageView(image: UIImage(systemName: habit.icon))
        icon.tintColor = AppTheme.darkGreen
        icon.translatesAutoresizingMaskIntoConstraints = false
        iconBg.addSubview(icon)
        
        let title = UILabel()
        title.text = habit.title
        title.font = .systemFont(ofSize: 15, weight: .semibold)
        title.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(title)
        
        let activeLabel = UILabel()
        activeLabel.text = "Scheduled"
        activeLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        activeLabel.textColor = AppTheme.darkGreen
        activeLabel.backgroundColor = AppTheme.primaryGreen.withAlphaComponent(0.14)
        activeLabel.textAlignment = .center
        activeLabel.layer.cornerRadius = 10
        activeLabel.clipsToBounds = true
        activeLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(activeLabel)
        
        NSLayoutConstraint.activate([
            card.heightAnchor.constraint(equalToConstant: 72),
            
            iconBg.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            iconBg.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            iconBg.widthAnchor.constraint(equalToConstant: 44),
            iconBg.heightAnchor.constraint(equalToConstant: 44),
            
            icon.centerXAnchor.constraint(equalTo: iconBg.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: iconBg.centerYAnchor),
            icon.widthAnchor.constraint(equalToConstant: 20),
            icon.heightAnchor.constraint(equalToConstant: 20),
            
            title.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            title.leadingAnchor.constraint(equalTo: iconBg.trailingAnchor, constant: 12),
            title.trailingAnchor.constraint(equalTo: activeLabel.leadingAnchor, constant: -8),
            
            activeLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            activeLabel.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            activeLabel.widthAnchor.constraint(equalToConstant: 82),
            activeLabel.heightAnchor.constraint(equalToConstant: 24)
        ])
        
        return card
    }
    
    @objc private func gotItTapped() {
        // Dismiss down to the root view controller or main tab bar.
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController?.dismiss(animated: true, completion: nil)
        } else {
            presentingViewController?.presentingViewController?.dismiss(animated: true)
        }
    }
}
