//
//  RewardBoardViewController.swift
//  reward Cells
//
//  Created by Aakash Singh Ranswal on 16/03/26.
//

import UIKit

class RewardBoardViewController: UIViewController {

    @IBOutlet weak var collectionView: UICollectionView!

    var rewards: [Reward] = sampleRewards

    private let cellIdentifier = "reward_modern_cell"

    override func viewDidLoad() {
        super.viewDidLoad()
        setupCollectionView()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupNavigationBar()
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
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: "AddNewRewardViewController")
        present(vc, animated: true)
    }

    override func shouldPerformSegue(withIdentifier identifier: String, sender: Any?) -> Bool {
        if identifier == "view_rewards" {
            return false
        }
        return true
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

                // Create a new entry to increment redeemCount
                let newEntry = RewardEntry(
                    id: UUID(),
                    rewardId: reward.id,
                    title: "Claimed",
                    date: Date()
                )

                // Update the local array
                self.rewards[indexPath.item].entries.append(newEntry)

                // Reload the specific cell
                self.collectionView.reloadItems(at: [indexPath])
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
