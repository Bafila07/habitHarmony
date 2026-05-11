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
        l.textColor = .label
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let emptyLabel: UILabel = {
        let l = UILabel()
        l.text = "No memories yet"
        l.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        l.textColor = .secondaryLabel
        l.textAlignment = .center
        l.isHidden = true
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
        contentView.addSubview(emptyLabel)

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

        NSLayoutConstraint.activate([
            // Title
            sectionTitleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            sectionTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),

            // Collection View
            collectionView.topAnchor.constraint(equalTo: sectionTitleLabel.bottomAnchor, constant: 12),
            collectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            collectionView.heightAnchor.constraint(equalToConstant: 175),

            // Empty Label
            emptyLabel.centerXAnchor.constraint(equalTo: collectionView.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: collectionView.centerYAnchor),

            collectionView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    // MARK: - Configure

    func configure(with months: [MemoryMonthDisplay]) {
        self.months = months

        emptyLabel.isHidden = true
        collectionView.isHidden = false

        collectionView.reloadData()
    }


    // Prevent reuse bugs
    override func prepareForReuse() {
        super.prepareForReuse()
        months = []
        onMonthSelected = nil
        onAddPhotoSelected = nil
        collectionView.reloadData()
    }
}

// MARK: - CollectionView

extension MemoriesTableViewCell: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return months.count + 1
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        if indexPath.item == 0 {
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: AddPhotoCardCell.reuseID,
                for: indexPath
            ) as! AddPhotoCardCell
            return cell
        }

        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: MemoryCardCell.reuseID,
            for: indexPath
        ) as! MemoryCardCell

        let month = months[indexPath.item - 1]
        cell.configure(with: month)

        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.item == 0 {
            onAddPhotoSelected?()
            return
        }
        onMonthSelected?(months[indexPath.item - 1])
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {

        let cardWidth = UIScreen.main.bounds.width * 0.30
        return CGSize(width: cardWidth, height: 175)
    }
}
