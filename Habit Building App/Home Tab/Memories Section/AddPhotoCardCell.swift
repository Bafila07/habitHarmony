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
    
    private let dashedCircleLayer: CAShapeLayer = {
        let layer = CAShapeLayer()
        layer.strokeColor = AppTheme.cardBorder.cgColor
        layer.fillColor = nil
        layer.lineWidth = 1.5
        layer.lineDashPattern = [4, 3]
        return layer
    }()
    
    private let plusImageView: UIImageView = {
        let iv = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 34, weight: .medium)
        iv.image = UIImage(systemName: "plus", withConfiguration: config)
        iv.tintColor = AppTheme.darkGreen
        iv.contentMode = .center
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let l = UILabel()
        l.text = "Add Photo"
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
    
    // MARK: - Layout
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        let circleSide: CGFloat = 64
        let circleRect = CGRect(
            x: (contentView.bounds.width - circleSide) / 2,
            y: (contentView.bounds.height - circleSide) / 2 - 10,
            width: circleSide,
            height: circleSide
        )
        dashedCircleLayer.path = UIBezierPath(ovalIn: circleRect).cgPath
        
        layer.shadowPath = UIBezierPath(
            roundedRect: contentView.frame,
            cornerRadius: contentView.layer.cornerRadius
        ).cgPath
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        contentView.clipsToBounds = true
        contentView.layer.cornerRadius = 20
        contentView.backgroundColor = AppTheme.softGreenBackground
        backgroundColor = .clear
        
        layer.shadowColor = UIColor.clear.cgColor // Flat design as per image
        
        contentView.layer.addSublayer(dashedCircleLayer)
        contentView.addSubview(plusImageView)
        contentView.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            plusImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            plusImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor, constant: -10),
            
            titleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -18),
            titleLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor)
        ])
    }
}
