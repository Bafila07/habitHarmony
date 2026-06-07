//
//  RewardBoardViewController.swift
//  reward Cells
//
//  Created by Aakash Singh Ranswal on 16/03/26.
//

import UIKit

class RewardBoardViewController: UIViewController {

    @IBOutlet weak var collectionView: UICollectionView!

    private var rewards: [Reward] = []

    private let cellIdentifier = "reward_programmatic_cell"
    
    private let headerContainer = UIView()
    private let bottomContainer = UIView()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupCollectionView()
        setupCustomUI()
        reloadRewards()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        reloadRewards()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    private func setupCustomUI() {
        view.backgroundColor = AppTheme.background
        
        // --- HEADER ---
        headerContainer.backgroundColor = AppTheme.background
        headerContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headerContainer)
        
        let grabber = UIView()
        grabber.backgroundColor = .systemGray4
        grabber.layer.cornerRadius = 2.5
        grabber.translatesAutoresizingMaskIntoConstraints = false
        headerContainer.addSubview(grabber)
        
        let closeButton = UIButton(type: .system)
        let closeConfig = UIImage.SymbolConfiguration(pointSize: 12, weight: .bold)
        closeButton.setImage(UIImage(systemName: "xmark", withConfiguration: closeConfig), for: .normal)
        closeButton.tintColor = AppTheme.darkGreen
        closeButton.backgroundColor = AppTheme.softGreenBackground
        closeButton.layer.cornerRadius = 16
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        headerContainer.addSubview(closeButton)
        
        let trophyLabel = UILabel()
        trophyLabel.text = "🏆"
        trophyLabel.font = .systemFont(ofSize: 42)
        trophyLabel.translatesAutoresizingMaskIntoConstraints = false
        headerContainer.addSubview(trophyLabel)
        
        let titleLabel = UILabel()
        titleLabel.text = "Reward Board"
        titleLabel.font = .systemFont(ofSize: 20, weight: .bold)
        titleLabel.textColor = AppTheme.darkGreen
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let subtitleLabel = UILabel()
        subtitleLabel.text = "Collect stars together and unlock exciting rewards!"
        subtitleLabel.font = .systemFont(ofSize: 13, weight: .regular)
        subtitleLabel.textColor = AppTheme.mutedText
        subtitleLabel.numberOfLines = 0
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let textStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        textStack.axis = .vertical
        textStack.spacing = 4
        textStack.alignment = .leading
        textStack.translatesAutoresizingMaskIntoConstraints = false
        headerContainer.addSubview(textStack)
        
        NSLayoutConstraint.activate([
            headerContainer.topAnchor.constraint(equalTo: view.topAnchor),
            headerContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerContainer.heightAnchor.constraint(equalToConstant: 130),
            
            grabber.topAnchor.constraint(equalTo: headerContainer.topAnchor, constant: 12),
            grabber.centerXAnchor.constraint(equalTo: headerContainer.centerXAnchor),
            grabber.widthAnchor.constraint(equalToConstant: 40),
            grabber.heightAnchor.constraint(equalToConstant: 5),
            
            closeButton.topAnchor.constraint(equalTo: headerContainer.topAnchor, constant: 24),
            closeButton.trailingAnchor.constraint(equalTo: headerContainer.trailingAnchor, constant: -20),
            closeButton.widthAnchor.constraint(equalToConstant: 32),
            closeButton.heightAnchor.constraint(equalToConstant: 32),
            
            trophyLabel.leadingAnchor.constraint(equalTo: headerContainer.leadingAnchor, constant: 20),
            trophyLabel.bottomAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: -20),
            
            textStack.leadingAnchor.constraint(equalTo: trophyLabel.trailingAnchor, constant: 12),
            textStack.trailingAnchor.constraint(lessThanOrEqualTo: closeButton.leadingAnchor, constant: -12),
            textStack.centerYAnchor.constraint(equalTo: trophyLabel.centerYAnchor)
        ])
        
        // --- BOTTOM ---
//        bottomContainer.backgroundColor = UIColor(red: 0.95, green: 0.93, blue: 0.98, alpha: 1.0)
//        bottomContainer.layer.cornerRadius = 24
//        bottomContainer.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
//        bottomContainer.translatesAutoresizingMaskIntoConstraints = false
//        view.addSubview(bottomContainer)
//        
//        // Add subtle gradient to bottom container
//        let gradient = CAGradientLayer()
//        gradient.colors = [
//            UIColor(red: 0.95, green: 0.93, blue: 0.98, alpha: 1.0).cgColor,
//            UIColor(red: 0.9, green: 0.88, blue: 0.95, alpha: 1.0).cgColor
//        ]
//        gradient.locations = [0.0, 1.0]
//        gradient.cornerRadius = 24
//        gradient.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
//        
//        let gradientView = UIView()
//        gradientView.layer.insertSublayer(gradient, at: 0)
//        gradientView.translatesAutoresizingMaskIntoConstraints = false
//        gradientView.layer.cornerRadius = 24
//        gradientView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
//        gradientView.clipsToBounds = true
//        bottomContainer.addSubview(gradientView)
//        
//        let bottomTitle = UILabel()
//        bottomTitle.text = "Keep going!"
//        bottomTitle.font = .systemFont(ofSize: 15, weight: .bold)
//        bottomTitle.textColor = .black
//        bottomTitle.translatesAutoresizingMaskIntoConstraints = false
//        
//        let bottomSub = UILabel()
//        bottomSub.text = "More check-ins, more stars, more rewards."
//        bottomSub.font = .systemFont(ofSize: 11, weight: .regular)
//        bottomSub.textColor = .secondaryLabel
//        bottomSub.translatesAutoresizingMaskIntoConstraints = false
//        
//        let bottomStack = UIStackView(arrangedSubviews: [bottomTitle, bottomSub])
//        bottomStack.axis = .vertical
//        bottomStack.spacing = 2
//        bottomStack.translatesAutoresizingMaskIntoConstraints = false
//        bottomContainer.addSubview(bottomStack)
//        
//        let giftLabel = UILabel()
//        giftLabel.text = "🎁"
//        giftLabel.font = .systemFont(ofSize: 50)
//        giftLabel.translatesAutoresizingMaskIntoConstraints = false
//        bottomContainer.addSubview(giftLabel)
        
//        NSLayoutConstraint.activate([
//            bottomContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor),
//            bottomContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
//            bottomContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
//            bottomContainer.heightAnchor.constraint(equalToConstant: 100),
//            
//            gradientView.topAnchor.constraint(equalTo: bottomContainer.topAnchor),
//            gradientView.leadingAnchor.constraint(equalTo: bottomContainer.leadingAnchor),
//            gradientView.trailingAnchor.constraint(equalTo: bottomContainer.trailingAnchor),
//            gradientView.bottomAnchor.constraint(equalTo: bottomContainer.bottomAnchor),
//            
//            bottomStack.leadingAnchor.constraint(equalTo: bottomContainer.leadingAnchor, constant: 20),
//            bottomStack.centerYAnchor.constraint(equalTo: bottomContainer.centerYAnchor, constant: -8),
//            bottomStack.trailingAnchor.constraint(lessThanOrEqualTo: giftLabel.leadingAnchor, constant: -8),
//            
//            giftLabel.trailingAnchor.constraint(equalTo: bottomContainer.trailingAnchor, constant: -20),
//            giftLabel.bottomAnchor.constraint(equalTo: bottomContainer.bottomAnchor, constant: -16)
//        ])
//        
        // Adjust layout of gradient after frames are set
     //   DispatchQueue.main.async {
        //    gradient.frame = gradientView.bounds
      //  }
        
        // Adjust collection view insets so it scrolls under the header and footer
        collectionView.contentInset = UIEdgeInsets(top: 130, left: 0, bottom: 100, right: 0)
        collectionView.verticalScrollIndicatorInsets = collectionView.contentInset
    }
    
    @objc private func closeTapped() {
        dismiss(animated: true)
    }

    func setupCollectionView() {
        collectionView.backgroundColor = AppTheme.background
        collectionView.register(RewardProgrammaticCell.self, forCellWithReuseIdentifier: cellIdentifier)
        collectionView.collectionViewLayout = createLayout()
        collectionView.dataSource = self
        collectionView.delegate = self
    }

    @IBAction func addRewardTapped(_ sender: UIBarButtonItem) {
        let alert = UIAlertController(
            title: "New Reward",
            message: "Add a reward your child can redeem.",
            preferredStyle: .alert
        )

        alert.addTextField { textField in
            textField.placeholder = "Reward name"
            textField.autocapitalizationType = .sentences
        }

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Add", style: .default) { [weak self] _ in
            let name = alert.textFields?.first?.text ?? ""
            RewardDataModel.shared.addReward(name: name)
            self?.reloadRewards()
        })

        present(alert, animated: true)
    }

    override func shouldPerformSegue(withIdentifier identifier: String, sender: Any?) -> Bool {
        if identifier == "view_rewards" {
            return false
        }
        return true
    }
    
    private func reloadRewards() {
        rewards = RewardDataModel.shared.getRewards()
        collectionView?.reloadData()
    }
}

extension RewardBoardViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return rewards.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellIdentifier, for: indexPath) as! RewardProgrammaticCell
        
        let reward = rewards[indexPath.item]
        cell.configure(with: reward)
        
        // Handle custom claim button tap closure directly in the cell
        cell.onClaimTapped = { [weak self] in
            self?.handleClaim(at: indexPath)
        }
        
        return cell
    }
}

extension RewardBoardViewController: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        // Tapping the cell can still show claim, or do nothing since we have a button now.
        // Let's keep the legacy behavior if they tap the cell itself instead of the button.
        handleClaim(at: indexPath)
    }
    
    private func handleClaim(at indexPath: IndexPath) {
        let reward = rewards[indexPath.item]

        let alert = UIAlertController(
            title: "Claim Reward",
            message: "Would you like to give the '\(reward.name)' reward to your child?",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        alert.addAction(UIAlertAction(title: "Yes, Give Reward", style: .default) { [weak self] _ in
            guard let self = self else { return }

            RewardDataModel.shared.addEntry(to: reward.id, title: "Claimed", date: Date())
            self.reloadRewards()
        })

        present(alert, animated: true)
    }

    func createLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .fractionalHeight(1.0)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .absolute(64)
        )
        let group = NSCollectionLayoutGroup.vertical(
            layoutSize: groupSize,
            subitems: [item]
        )

        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 12
        section.contentInsets = NSDirectionalEdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)

        return UICollectionViewCompositionalLayout(section: section)
    }
}

// --- NEW PROGRAMMATIC CELL ---
class RewardProgrammaticCell: UICollectionViewCell {
    
    let iconContainer = UIView()
    let iconLabel = UILabel()
    let titleLabel = UILabel()
    let claimButton = UIButton(type: .system)
    
    var onClaimTapped: (() -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.backgroundColor = AppTheme.cardBackground
        contentView.layer.cornerRadius = 16
        contentView.layer.borderWidth = 1.0
        contentView.layer.borderColor = AppTheme.cardBorder.cgColor
        
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 8
        layer.shadowOpacity = 0.03
        layer.masksToBounds = false
        contentView.layer.masksToBounds = true
        
        iconContainer.backgroundColor = AppTheme.softTint(AppTheme.warning, alpha: 0.15)
        iconContainer.layer.cornerRadius = 20
        iconContainer.translatesAutoresizingMaskIntoConstraints = false
        
        iconLabel.text = "⭐"
        iconLabel.font = .systemFont(ofSize: 18)
        iconLabel.translatesAutoresizingMaskIntoConstraints = false
        
        titleLabel.font = .systemFont(ofSize: 12, weight: .medium)
        titleLabel.textColor = .label
        titleLabel.numberOfLines = 2
        
        titleLabel.lineBreakMode = .byTruncatingTail

        titleLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        claimButton.setContentCompressionResistancePriority(.required, for: .horizontal)

        claimButton.setContentHuggingPriority(.required, for: .horizontal)
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        claimButton.layer.cornerRadius = 14
        claimButton.titleLabel?.font = .systemFont(ofSize: 12, weight: .semibold)
        claimButton.translatesAutoresizingMaskIntoConstraints = false
        var initialConfiguration = claimButton.configuration ?? .plain()
        initialConfiguration.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 10, bottom: 0, trailing: 10)
        claimButton.configuration = initialConfiguration
        
        // Prevent button text from getting truncated by long titles
        claimButton.setContentCompressionResistancePriority(.required, for: .horizontal)
        
        claimButton.addTarget(self, action: #selector(claimButtonAction), for: .touchUpInside)
        
        contentView.addSubview(iconContainer)
        iconContainer.addSubview(iconLabel)
        contentView.addSubview(titleLabel)
        contentView.addSubview(claimButton)
        
        NSLayoutConstraint.activate([
            iconContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            iconContainer.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            iconContainer.widthAnchor.constraint(equalToConstant: 40),
            iconContainer.heightAnchor.constraint(equalToConstant: 40),
            
            iconLabel.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconLabel.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            
            titleLabel.leadingAnchor.constraint(equalTo: iconContainer.trailingAnchor, constant: 16),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            
            claimButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            claimButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            claimButton.leadingAnchor.constraint(equalTo: titleLabel.trailingAnchor, constant: 12),
            claimButton.heightAnchor.constraint(equalToConstant: 28),
            //claimButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 75)
            claimButton.widthAnchor.constraint(equalToConstant: 110)
        ])
    }
    
    func configure(with reward: Reward) {
        titleLabel.text = reward.name
        
        let count = reward.redeemCount
        if count == 0 {
            claimButton.setTitle("Claim", for: .normal)
            claimButton.setTitleColor(AppTheme.primaryGreen, for: .normal)
            claimButton.backgroundColor = .clear
            claimButton.layer.borderWidth = 1.0
            claimButton.layer.borderColor = AppTheme.primaryGreen.cgColor
            
            let config = UIImage.SymbolConfiguration(pointSize: 10, weight: .semibold)
            claimButton.setImage(UIImage(systemName: "gift", withConfiguration: config), for: .normal)
            claimButton.tintColor = AppTheme.primaryGreen
            claimButton.semanticContentAttribute = .forceLeftToRight
            claimButton.imageView?.contentMode = .scaleAspectFit
            var buttonConfiguration = claimButton.configuration ?? .plain()
            buttonConfiguration.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 12, bottom: 0, trailing: 12)
            claimButton.configuration = buttonConfiguration
        } else {
            let titleText = count == 1 ? "Claimed" : "Claimed ×\(count)"
            claimButton.setTitle(titleText, for: .normal)
            claimButton.setTitleColor(AppTheme.darkGreen, for: .normal)
            claimButton.backgroundColor = AppTheme.softGreenBackground
            claimButton.layer.borderWidth = 0
            
            let config = UIImage.SymbolConfiguration(pointSize: 10, weight: .semibold)
            claimButton.setImage(UIImage(systemName: "checkmark.circle.fill", withConfiguration: config), for: .normal)
            claimButton.tintColor = AppTheme.darkGreen
            claimButton.semanticContentAttribute = .forceLeftToRight
            claimButton.imageView?.contentMode = .scaleAspectFit
            var buttonConfiguration = claimButton.configuration ?? .plain()
            buttonConfiguration.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 12, bottom: 0, trailing: 12)
            claimButton.configuration = buttonConfiguration
        }
    }
    
    @objc private func claimButtonAction() {
        onClaimTapped?()
    }
}
