//
//  AddPhotoCardCell.swift
//  Habit Harmony
//
//  Created by GEU on 10/04/26.
//

import UIKit

class AddPhotoCardCell: UICollectionViewCell {
    
    static let reuseID = "AddPhotoCardCell"
    
    // MARK: - UI Elements
    
    private let avatarCircle: UIView = {
        let view = UIView()
        view.backgroundColor = AppTheme.darkGreen
        view.layer.cornerRadius = 26
        view.translatesAutoresizingMaskIntoConstraints = false
        view.clipsToBounds = false
        return view
    }()
    
    private let avatarImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 26
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.isHidden = true
        return iv
    }()
    
    private let avatarLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // WhatsApp style green overlapping plus container
    private let plusContainer: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 0.15, green: 0.75, blue: 0.35, alpha: 1.0) // WhatsApp vibrant green
        view.layer.cornerRadius = 11
        view.layer.borderColor = UIColor.white.cgColor
        view.layer.borderWidth = 2.0
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let plusImageView: UIImageView = {
        let iv = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 10, weight: .bold)
        iv.image = UIImage(systemName: "plus", withConfiguration: config)
        iv.tintColor = .white
        iv.contentMode = .center
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let l = UILabel()
        l.text = "Add\nPhoto"
        l.numberOfLines = 2
        l.font = UIFont.systemFont(ofSize: 11, weight: .bold)
        l.textColor = AppTheme.darkGreen
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    // MARK: - Init
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        contentView.clipsToBounds = false // Allow plusContainer to overflow slightly
        contentView.layer.cornerRadius = 20
        contentView.backgroundColor = AppTheme.softGreenBackground
        backgroundColor = .clear
        
        contentView.addSubview(avatarCircle)
        avatarCircle.addSubview(avatarImageView)
        avatarCircle.addSubview(avatarLabel)
        
        contentView.addSubview(plusContainer)
        plusContainer.addSubview(plusImageView)
        
        contentView.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            // Center the avatar base circle
            avatarCircle.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            avatarCircle.centerYAnchor.constraint(equalTo: contentView.centerYAnchor, constant: -14),
            avatarCircle.widthAnchor.constraint(equalToConstant: 52),
            avatarCircle.heightAnchor.constraint(equalToConstant: 52),
            
            // Constrain image and label to fill/center in base circle
            avatarImageView.topAnchor.constraint(equalTo: avatarCircle.topAnchor),
            avatarImageView.leadingAnchor.constraint(equalTo: avatarCircle.leadingAnchor),
            avatarImageView.trailingAnchor.constraint(equalTo: avatarCircle.trailingAnchor),
            avatarImageView.bottomAnchor.constraint(equalTo: avatarCircle.bottomAnchor),
            
            avatarLabel.centerXAnchor.constraint(equalTo: avatarCircle.centerXAnchor),
            avatarLabel.centerYAnchor.constraint(equalTo: avatarCircle.centerYAnchor),
            
            // WhatsApp overlap badge on the bottom right of the base circle
            plusContainer.trailingAnchor.constraint(equalTo: avatarCircle.trailingAnchor, constant: 2),
            plusContainer.bottomAnchor.constraint(equalTo: avatarCircle.bottomAnchor, constant: 2),
            plusContainer.widthAnchor.constraint(equalToConstant: 20),
            plusContainer.heightAnchor.constraint(equalToConstant: 20),
            
            // Center the plus icon in the badge
            plusImageView.centerXAnchor.constraint(equalTo: plusContainer.centerXAnchor),
            plusImageView.centerYAnchor.constraint(equalTo: plusContainer.centerYAnchor),
            
            // Title Label below the circle with a very tight gap
            titleLabel.topAnchor.constraint(equalTo: avatarCircle.bottomAnchor, constant: 8),
            titleLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4)
        ])
    }
    
    // MARK: - Configuration
    
    func configureCell() {
        // Load avatar image dynamically
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        let avatarPath = paths[0].appendingPathComponent("profile_avatar.png").path
        
        if FileManager.default.fileExists(atPath: avatarPath), let image = UIImage(contentsOfFile: avatarPath) {
            avatarImageView.image = image
            avatarImageView.isHidden = false
            avatarLabel.isHidden = true
            avatarCircle.backgroundColor = .clear
        } else {
            avatarImageView.isHidden = true
            avatarLabel.isHidden = false
            avatarCircle.backgroundColor = AppTheme.darkGreen
            
            // Fallback: Fetch user profile name initials from DatabaseManager
            if let profile = DatabaseManager.shared.currentUserProfile() {
                let parts = profile.name.split(separator: " ")
                if parts.isEmpty {
                    avatarLabel.text = "P"
                } else {
                    let initials = parts.prefix(2).compactMap { $0.first }.map { String($0) }.joined()
                    avatarLabel.text = initials.uppercased()
                }
            } else {
                avatarLabel.text = "P"
            }
        }
    }
}
