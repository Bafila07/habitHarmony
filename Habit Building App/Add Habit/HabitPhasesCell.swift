//
//  HabitPhasesCell.swift
//  Habit Harmony
//
//  Created by GEU on 02/02/26.
//

import UIKit

class HabitPhasesCell: UICollectionViewCell {

    // MARK: - Legacy XIB Outlets (Kept for safe XIB loading)
    @IBOutlet weak var iconImage: UIImageView?
    @IBOutlet weak var titleLabel: UILabel?
    @IBOutlet weak var subtitleLabel: UILabel?
    @IBOutlet weak var progressBar: UIProgressView?
    @IBOutlet weak var progressLabel: UILabel?
    @IBOutlet weak var cardView: UIView?

    // MARK: - Programmatic UI
    private let pCardView = UIView()
    private let pIconContainer = UIView()
    private let pIconImage = UIImageView()
    
    private let pTitleLabel = UILabel()
    private let pSubtitleLabel = UILabel()
    
    private let pStatusPill = UIView()
    private let pStatusIcon = UIImageView()
    private let pStatusLabel = UILabel()
    
    private let pArrowContainer = UIView()
    private let pArrowIcon = UIImageView()
    
    private let pProgressBar = UIProgressView(progressViewStyle: .default)
    
    private let pProgressValueLabel = UILabel()
    private let pProgressTextLabel = UILabel()

    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }

    private func setupUI() {
        // Clear old XIB subviews from contentView
        contentView.subviews.forEach { $0.removeFromSuperview() }
        
        contentView.backgroundColor = .clear
        backgroundColor = .clear
        
        // Card
        pCardView.backgroundColor = AppTheme.cardBackground
        pCardView.layer.cornerRadius = 20
        pCardView.layer.shadowColor = UIColor(red: 0.20, green: 0.18, blue: 0.40, alpha: 1.0).cgColor
        pCardView.layer.shadowOpacity = 0.06
        pCardView.layer.shadowRadius = 8
        pCardView.layer.shadowOffset = CGSize(width: 0, height: 4)
        pCardView.layer.borderWidth = 1
        pCardView.layer.borderColor = UIColor.systemGray6.cgColor
        pCardView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(pCardView)
        
        // Icon
        pIconContainer.layer.cornerRadius = 14
        pIconContainer.translatesAutoresizingMaskIntoConstraints = false
        pCardView.addSubview(pIconContainer)
        
        pIconImage.contentMode = .scaleAspectFit
        pIconImage.translatesAutoresizingMaskIntoConstraints = false
        pIconContainer.addSubview(pIconImage)
        
        // Labels
        pTitleLabel.font = UIFont.systemFont(ofSize: 17, weight: .bold)
        pTitleLabel.textColor = AppTheme.darkGreen
        pTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        pCardView.addSubview(pTitleLabel)
        
        pSubtitleLabel.font = UIFont.systemFont(ofSize: 13, weight: .regular)
        pSubtitleLabel.textColor = .systemGray
        pSubtitleLabel.numberOfLines = 2
        pSubtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        pCardView.addSubview(pSubtitleLabel)
        
        // Status Pill
        pStatusPill.layer.cornerRadius = 12
        pStatusPill.translatesAutoresizingMaskIntoConstraints = false
        pCardView.addSubview(pStatusPill)
        
        pStatusIcon.contentMode = .scaleAspectFit
        pStatusIcon.translatesAutoresizingMaskIntoConstraints = false
        pStatusPill.addSubview(pStatusIcon)
        
        pStatusLabel.font = UIFont.systemFont(ofSize: 11, weight: .semibold)
        pStatusLabel.translatesAutoresizingMaskIntoConstraints = false
        pStatusPill.addSubview(pStatusLabel)
        
        // Arrow
        pArrowContainer.layer.cornerRadius = 15
        pArrowContainer.translatesAutoresizingMaskIntoConstraints = false
        pCardView.addSubview(pArrowContainer)
        
        pArrowIcon.image = UIImage(systemName: "chevron.right")
        pArrowIcon.contentMode = .scaleAspectFit
        let config = UIImage.SymbolConfiguration(pointSize: 12, weight: .bold)
        pArrowIcon.preferredSymbolConfiguration = config
        pArrowIcon.translatesAutoresizingMaskIntoConstraints = false
        pArrowContainer.addSubview(pArrowIcon)
        
        // Progress
        pProgressBar.layer.cornerRadius = 2
        pProgressBar.clipsToBounds = true
        pProgressBar.trackTintColor = AppTheme.lightGreen.withAlphaComponent(0.26)
        pProgressBar.translatesAutoresizingMaskIntoConstraints = false
        pCardView.addSubview(pProgressBar)
        
        pProgressValueLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        pProgressValueLabel.textAlignment = .center
        pProgressValueLabel.translatesAutoresizingMaskIntoConstraints = false
        pCardView.addSubview(pProgressValueLabel)
        
        pProgressTextLabel.text = "Progress"
        pProgressTextLabel.font = UIFont.systemFont(ofSize: 11, weight: .medium)
        pProgressTextLabel.textColor = .systemGray
        pProgressTextLabel.textAlignment = .center
        pProgressTextLabel.adjustsFontSizeToFitWidth = true
        pProgressTextLabel.minimumScaleFactor = 0.82
        pProgressTextLabel.translatesAutoresizingMaskIntoConstraints = false
        pCardView.addSubview(pProgressTextLabel)
        
        // Layout Constraints
        NSLayoutConstraint.activate([
            pCardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            pCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            pCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            pCardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            pIconContainer.topAnchor.constraint(equalTo: pCardView.topAnchor, constant: 18),
            pIconContainer.leadingAnchor.constraint(equalTo: pCardView.leadingAnchor, constant: 18),
            pIconContainer.widthAnchor.constraint(equalToConstant: 52),
            pIconContainer.heightAnchor.constraint(equalToConstant: 52),
            
            pIconImage.centerXAnchor.constraint(equalTo: pIconContainer.centerXAnchor),
            pIconImage.centerYAnchor.constraint(equalTo: pIconContainer.centerYAnchor),
            pIconImage.widthAnchor.constraint(equalToConstant: 28),
            pIconImage.heightAnchor.constraint(equalToConstant: 28),
            
            pTitleLabel.topAnchor.constraint(equalTo: pCardView.topAnchor, constant: 20),
            pTitleLabel.leadingAnchor.constraint(equalTo: pIconContainer.trailingAnchor, constant: 16),
            pTitleLabel.trailingAnchor.constraint(equalTo: pArrowContainer.leadingAnchor, constant: -12),
            
            pSubtitleLabel.topAnchor.constraint(equalTo: pTitleLabel.bottomAnchor, constant: 4),
            pSubtitleLabel.leadingAnchor.constraint(equalTo: pTitleLabel.leadingAnchor),
            pSubtitleLabel.trailingAnchor.constraint(equalTo: pTitleLabel.trailingAnchor),
            
            pStatusPill.topAnchor.constraint(equalTo: pSubtitleLabel.bottomAnchor, constant: 10),
            pStatusPill.leadingAnchor.constraint(equalTo: pTitleLabel.leadingAnchor),
            pStatusPill.heightAnchor.constraint(equalToConstant: 24),
            
            pStatusIcon.centerYAnchor.constraint(equalTo: pStatusPill.centerYAnchor),
            pStatusIcon.leadingAnchor.constraint(equalTo: pStatusPill.leadingAnchor, constant: 8),
            pStatusIcon.widthAnchor.constraint(equalToConstant: 10),
            pStatusIcon.heightAnchor.constraint(equalToConstant: 10),
            
            pStatusLabel.centerYAnchor.constraint(equalTo: pStatusPill.centerYAnchor),
            pStatusLabel.leadingAnchor.constraint(equalTo: pStatusIcon.trailingAnchor, constant: 6),
            pStatusLabel.trailingAnchor.constraint(equalTo: pStatusPill.trailingAnchor, constant: -10),
            
            pArrowContainer.centerYAnchor.constraint(equalTo: pSubtitleLabel.centerYAnchor),
            pArrowContainer.trailingAnchor.constraint(equalTo: pCardView.trailingAnchor, constant: -18),
            pArrowContainer.widthAnchor.constraint(equalToConstant: 30),
            pArrowContainer.heightAnchor.constraint(equalToConstant: 30),
            
            pArrowIcon.centerXAnchor.constraint(equalTo: pArrowContainer.centerXAnchor),
            pArrowIcon.centerYAnchor.constraint(equalTo: pArrowContainer.centerYAnchor),
            
            pProgressTextLabel.bottomAnchor.constraint(equalTo: pCardView.bottomAnchor, constant: -18),
            pProgressTextLabel.trailingAnchor.constraint(equalTo: pCardView.trailingAnchor, constant: -24),
            
            pProgressValueLabel.bottomAnchor.constraint(equalTo: pProgressTextLabel.topAnchor, constant: -2),
            pProgressValueLabel.centerXAnchor.constraint(equalTo: pProgressTextLabel.centerXAnchor),
            pProgressValueLabel.topAnchor.constraint(greaterThanOrEqualTo: pStatusPill.bottomAnchor, constant: 12),
            
            pProgressBar.centerYAnchor.constraint(equalTo: pProgressValueLabel.bottomAnchor),
            pProgressBar.leadingAnchor.constraint(equalTo: pCardView.leadingAnchor, constant: 20),
            pProgressBar.trailingAnchor.constraint(equalTo: pProgressValueLabel.leadingAnchor, constant: -20),
            pProgressBar.heightAnchor.constraint(equalToConstant: 4)
        ])
    }

    func configureCell(with phase: HabitPhase, progressSummary: HabitPhaseProgressSummary? = nil) {
        pTitleLabel.text = phase.title
        pSubtitleLabel.text = phase.subtitle
        
        pIconImage.image = UIImage(systemName: phase.icon)
        pIconImage.tintColor = phase.color
        pIconContainer.backgroundColor = phase.color.withAlphaComponent(0.12)
        
        pProgressBar.progressTintColor = phase.color
        let summary = progressSummary ?? HabitDataModel.shared.phaseProgressSummary(for: phase.type)
        pProgressBar.setProgress(summary.progress, animated: true)

        pProgressValueLabel.text = "\(summary.percent)%"
        pProgressValueLabel.textColor = phase.color
        pProgressTextLabel.text = progressText(for: summary)
        
        let statusText: String
        let iconName: String
        if phase.title.contains("Foundation") {
            statusText = "Routine"
            iconName = "figure.arms.open"
        } else if phase.title.contains("Growth") {
            statusText = "Creativity"
            iconName = "sparkles"
        } else if phase.title.contains("Responsibility") {
            statusText = "Independence"
            iconName = "star.fill"
        } else {
            statusText = "Learning"
            iconName = "character.book.closed.fill"
        }
        
        pStatusLabel.text = statusText
        pStatusLabel.textColor = phase.color
        
        pStatusIcon.image = UIImage(systemName: iconName)
        pStatusIcon.tintColor = phase.color
        
        pStatusPill.backgroundColor = phase.color.withAlphaComponent(0.12)
        
        pArrowContainer.backgroundColor = phase.color.withAlphaComponent(0.10)
        pArrowIcon.tintColor = phase.color

        accessibilityLabel = "\(phase.title), \(summary.percent)% complete, \(pProgressTextLabel.text ?? "")"
        accessibilityTraits = [.button]
    }

    private func progressText(for summary: HabitPhaseProgressSummary) -> String {
        if summary.totalHabits == 0 {
            return "No habits yet"
        }

        if summary.elapsedDays == 0 {
            return "\(summary.activeHabits) active"
        }

        return "\(summary.completedDays)/\(summary.elapsedDays) days"
    }
}
