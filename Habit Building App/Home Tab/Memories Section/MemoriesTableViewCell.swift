//
//  MemoriesTableViewCell.swift
//  Habit Harmony
//
//  Created by GEU on 10/04/26.
//

import UIKit

class MemoriesTableViewCell: UITableViewCell {

    static let reuseID = "MemoriesTableViewCell"

    // MARK: - UI

    private let sectionTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Memories"
        l.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        l.textColor = AppTheme.darkGreen
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()



    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)

        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.showsHorizontalScrollIndicator = false
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()

    // MARK: - Data

    private var months: [MemoryMonthDisplay] = []
    var onMonthSelected: ((MemoryMonthDisplay) -> Void)?
    var onAddPhotoSelected: (() -> Void)?
    var onViewAllSelected: (() -> Void)?

    private var featuredMonth: MemoryMonthDisplay? {
        let currentMonth = Calendar.current.date(
            from: Calendar.current.dateComponents([.year, .month], from: Date())
        )

        if let currentMonth,
           let month = months.first(where: { Calendar.current.isDate($0.monthStart, inSameDayAs: currentMonth) }) {
            return month
        }

        return months.first
    }

    private var allMemories: [MemoryCardDisplay] {
        months
            .flatMap(\.memories)
            .sorted { $0.date > $1.date }
    }

    // MARK: - Init

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    // MARK: - Setup

    private func setupUI() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        contentView.addSubview(sectionTitleLabel)
        contentView.addSubview(collectionView)

        collectionView.delegate = self
        collectionView.dataSource = self

        collectionView.register(
            MemoryCardCell.self,
            forCellWithReuseIdentifier: MemoryCardCell.reuseID
        )
        collectionView.register(
            AddPhotoCardCell.self,
            forCellWithReuseIdentifier: AddPhotoCardCell.reuseID
        )
        collectionView.register(
            ViewAllMemoriesCardCell.self,
            forCellWithReuseIdentifier: ViewAllMemoriesCardCell.reuseID
        )

        NSLayoutConstraint.activate([
            // Title
            sectionTitleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            sectionTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),

            // Collection View
            collectionView.topAnchor.constraint(equalTo: sectionTitleLabel.bottomAnchor, constant: 12),
            collectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            collectionView.heightAnchor.constraint(equalToConstant: 175),

            collectionView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    // MARK: - Configure

    func configure(with months: [MemoryMonthDisplay]) {
        self.months = months

        collectionView.isHidden = false

        collectionView.reloadData()
    }


    // Prevent reuse bugs
    override func prepareForReuse() {
        super.prepareForReuse()
        months = []
        onMonthSelected = nil
        onAddPhotoSelected = nil
        onViewAllSelected = nil
        collectionView.reloadData()
    }
}

// MARK: - CollectionView

extension MemoriesTableViewCell: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return allMemories.isEmpty ? 1 : 3
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        if indexPath.item == 0 {
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: AddPhotoCardCell.reuseID,
                for: indexPath
            ) as! AddPhotoCardCell
            cell.configureCell()
            return cell
        }

        if indexPath.item == 2 {
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: ViewAllMemoriesCardCell.reuseID,
                for: indexPath
            ) as! ViewAllMemoriesCardCell
            cell.configure(with: Array(allMemories.shuffled().prefix(6)), count: allMemories.count)
            return cell
        }

        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: MemoryCardCell.reuseID,
            for: indexPath
        ) as! MemoryCardCell
        if let month = featuredMonth {
            cell.configure(with: month)
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.item == 0 {
            onAddPhotoSelected?()
            return
        }

        if indexPath.item == 2 {
            onViewAllSelected?()
            return
        }

        if let month = featuredMonth {
            onMonthSelected?(month)
        }
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {

        let cardWidth = (collectionView.bounds.width - 56) / 3
        return CGSize(width: cardWidth, height: 175)
    }
}

final class ViewAllMemoriesCardCell: UICollectionViewCell {

    static let reuseID = "ViewAllMemoriesCardCell"

    private let gridContainer = UIView()
    private let imageViews: [UIImageView] = (0..<4).map { _ in
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.backgroundColor = AppTheme.softGreenBackground
        return imageView
    }

    private let gradientLayer: CAGradientLayer = {
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor.clear.cgColor,
            UIColor.black.withAlphaComponent(0.82).cgColor
        ]
        gradient.locations = [0.38, 1.0]
        return gradient
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "View All"
        label.font = UIFont.systemFont(ofSize: 17, weight: .bold)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let countLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        label.textColor = UIColor.white.withAlphaComponent(0.86)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = contentView.bounds
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        imageViews.forEach { $0.image = nil }
    }

    private func setupUI() {
        contentView.clipsToBounds = true
        contentView.layer.cornerRadius = 20
        contentView.backgroundColor = AppTheme.softGreenBackground

        gridContainer.translatesAutoresizingMaskIntoConstraints = false
        gridContainer.clipsToBounds = true
        contentView.addSubview(gridContainer)
        contentView.layer.addSublayer(gradientLayer)
        contentView.addSubview(titleLabel)
        contentView.addSubview(countLabel)

        imageViews.forEach { gridContainer.addSubview($0) }

        NSLayoutConstraint.activate([
            gridContainer.topAnchor.constraint(equalTo: contentView.topAnchor),
            gridContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            gridContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            gridContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            imageViews[0].topAnchor.constraint(equalTo: gridContainer.topAnchor),
            imageViews[0].leadingAnchor.constraint(equalTo: gridContainer.leadingAnchor),
            imageViews[0].trailingAnchor.constraint(equalTo: gridContainer.centerXAnchor),
            imageViews[0].bottomAnchor.constraint(equalTo: gridContainer.centerYAnchor),

            imageViews[1].topAnchor.constraint(equalTo: gridContainer.topAnchor),
            imageViews[1].leadingAnchor.constraint(equalTo: gridContainer.centerXAnchor),
            imageViews[1].trailingAnchor.constraint(equalTo: gridContainer.trailingAnchor),
            imageViews[1].bottomAnchor.constraint(equalTo: gridContainer.centerYAnchor),

            imageViews[2].topAnchor.constraint(equalTo: gridContainer.centerYAnchor),
            imageViews[2].leadingAnchor.constraint(equalTo: gridContainer.leadingAnchor),
            imageViews[2].trailingAnchor.constraint(equalTo: gridContainer.centerXAnchor),
            imageViews[2].bottomAnchor.constraint(equalTo: gridContainer.bottomAnchor),

            imageViews[3].topAnchor.constraint(equalTo: gridContainer.centerYAnchor),
            imageViews[3].leadingAnchor.constraint(equalTo: gridContainer.centerXAnchor),
            imageViews[3].trailingAnchor.constraint(equalTo: gridContainer.trailingAnchor),
            imageViews[3].bottomAnchor.constraint(equalTo: gridContainer.bottomAnchor),

            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            titleLabel.bottomAnchor.constraint(equalTo: countLabel.topAnchor, constant: -2),

            countLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            countLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            countLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -14)
        ])
    }

    func configure(with memories: [MemoryCardDisplay], count: Int) {
        for (index, imageView) in imageViews.enumerated() {
            imageView.image = memories.indices.contains(index) ? memories[index].image : nil
        }

        countLabel.text = "\(count) memor\(count == 1 ? "y" : "ies")"
    }
}
