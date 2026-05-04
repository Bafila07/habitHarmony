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

    private let cellIdentifier = "reward_modern_cell"

    override func viewDidLoad() {
        super.viewDidLoad()
        setupCollectionView()
        reloadRewards()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupNavigationBar()
        reloadRewards()
    }

    private func setupNavigationBar() {
        // navigationController?.navigationBar.prefersLargeTitles = true
        // navigationItem.largeTitleDisplayMode = .always

        // Force refresh of the navigation bar state
        //navigationController?.navigationBar.sizeToFit()
    }

    func setupCollectionView() {
        collectionView.backgroundColor = .systemBackground
        collectionView.register(
            UINib(nibName: "RewardCollectionViewCell", bundle: nil),
            forCellWithReuseIdentifier: cellIdentifier)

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

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int)
        -> Int
    {
        return rewards.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath)
        -> UICollectionViewCell
    {
        let cell =
            collectionView.dequeueReusableCell(
                withReuseIdentifier: cellIdentifier,
                for: indexPath
            ) as! RewardCollectionViewCell

        let reward = rewards[indexPath.item]
        cell.configure(with: reward)

        return cell
    }
}

extension RewardBoardViewController: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let reward = rewards[indexPath.item]

        let alert = UIAlertController(
            title: "Claim Reward",
            message: "Would you like to give the '\(reward.name)' reward to your child?",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        alert.addAction(
            UIAlertAction(title: "Yes, Give Reward", style: .default) { [weak self] _ in
                guard let self = self else { return }

                RewardDataModel.shared.addEntry(
                    to: reward.id,
                    title: reward.name,
                    date: Date()
                )
                self.reloadRewards()
            })

        present(alert, animated: true)
    }

    func createLayout() -> UICollectionViewLayout {
        // ITEM
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .fractionalHeight(1.0)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        // GROUP
        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .absolute(88)
        )
        let group = NSCollectionLayoutGroup.vertical(
            layoutSize: groupSize,
            subitems: [item]
        )

        // SECTION
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 12
        section.contentInsets = NSDirectionalEdgeInsets(
            top: 16, leading: 16, bottom: 16, trailing: 16)

        return UICollectionViewCompositionalLayout(section: section)
    }
}
