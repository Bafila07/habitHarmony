//
//  MemoryCardCell.swift
//  Habit Harmony
//
//  Created by GEU on 10/04/26.
//

import UIKit

class MemoryCardCell: UICollectionViewCell {
    
    static let reuseID = "MemoryCardCell"
    
    // MARK: - UI Elements
    
    private let imageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.backgroundColor = UIColor(white: 0.9, alpha: 1)
        return iv
    }()
    
    private let gradientLayer: CAGradientLayer = {
        let g = CAGradientLayer()
        g.colors = [
            UIColor.clear.cgColor,
            UIColor.black.withAlphaComponent(0.85).cgColor,
        ]
        g.locations = [0.65, 1.0]
        return g
    }()

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        l.textColor = .white
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    private let dateLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 13, weight: .regular)
        l.textColor = UIColor.white.withAlphaComponent(0.85)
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
        gradientLayer.frame = contentView.bounds
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        contentView.clipsToBounds = true
        contentView.layer.cornerRadius = 20
        
        // Image
        contentView.addSubview(imageView)
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
        ])
        
        // Gradient (added on top of imageView layer)
        contentView.layer.addSublayer(gradientLayer)

        // Labels
        contentView.addSubview(titleLabel)
        contentView.addSubview(dateLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
            titleLabel.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor, constant: -14),
            titleLabel.bottomAnchor.constraint(equalTo: dateLabel.topAnchor, constant: -2),
            
            dateLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
            dateLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14),
            dateLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -14),
        ])
    }
    
    // MARK: - Configure
    
    // MARK: - Configure with Memory (OLD SYSTEM)
    func configure(with month: MemoryMonthDisplay) {
        imageView.image = month.coverImage
        titleLabel.text = month.title
        dateLabel.text = "\(month.itemCount) photo\(month.itemCount == 1 ? "" : "s")"

        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
    }
}
