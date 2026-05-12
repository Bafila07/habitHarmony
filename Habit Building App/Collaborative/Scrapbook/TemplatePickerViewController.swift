//
//  TemplatePickerViewController.swift
//  scrapbook
//
//  Created by GEU on 07/04/26.
//

import UIKit

class TemplatePickerViewController: UIViewController {
    
    @IBOutlet weak var collectionView: UICollectionView!
    
    let templates: [String] = [
        "frame1",
        "frame2",
        "frame3",
        "frame4"
    ]
    
    var selectedIndex: Int = 0
    var sourceImages: [UIImage] = []
    var collageTitle: String = "Collage"

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppTheme.background
        title = "Choose a Template"
        navigationController?.navigationBar.tintColor = AppTheme.darkGreen
        navigationController?.navigationBar.titleTextAttributes = [
            .foregroundColor: AppTheme.darkGreen,
            .font: UIFont.systemFont(ofSize: 18, weight: .bold)
        ]
        navigationController?.navigationBar.largeTitleTextAttributes = [
            .foregroundColor: AppTheme.darkGreen
        ]
        
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.backgroundColor = AppTheme.background
        collectionView.showsVerticalScrollIndicator = false
    }
    
}

extension TemplatePickerViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        templates.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "TemplateCell", for: indexPath)
        let imageView = cell.contentView.subviews.first as? UIImageView
        imageView?.image = UIImage(named: templates[indexPath.item])
        imageView?.contentMode = .scaleAspectFill
        imageView?.clipsToBounds = true
        cell.contentView.backgroundColor = AppTheme.cardBackground
        cell.contentView.layer.cornerRadius = 12
        cell.contentView.layer.borderWidth = 1
        cell.contentView.layer.borderColor = AppTheme.cardBorder.cgColor
        cell.contentView.layer.masksToBounds = true
        cell.layer.shadowColor = UIColor.black.cgColor
        cell.layer.shadowOpacity = 0.06
        cell.layer.shadowOffset = CGSize(width: 0, height: 4)
        cell.layer.shadowRadius = 10
        cell.layer.masksToBounds = false
        cell.clipsToBounds = false
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectedIndex = indexPath.item
        if sourceImages.isEmpty {
            presentCaptureFlow()
            return
        }

        let templateName = templates[indexPath.item]
        guard let collage = ScrapbookCollageRenderer.makeCollage(templateName: templateName, images: sourceImages) else {
            return
        }

        let previewVC = MemoryPreviewViewController(
            image: collage,
            titleText: collageTitle,
            descriptionText: "Share the collage or save it to Photos.",
            showsInfoPanel: false,
            shareAction: { preview in
                let alert = UIAlertController(
                    title: "Collage Options",
                    message: "Share the collage or save it to Photos.",
                    preferredStyle: .actionSheet
                )

                alert.addAction(UIAlertAction(title: "Save to Photos", style: .default) { _ in
                    UIImageWriteToSavedPhotosAlbum(collage, nil, nil, nil)
                })

                alert.addAction(UIAlertAction(title: "Download", style: .default) { _ in
                    let activityVC = UIActivityViewController(activityItems: [collage], applicationActivities: nil)
                    if let popover = activityVC.popoverPresentationController {
                        popover.sourceView = preview.view
                        popover.sourceRect = CGRect(x: preview.view.bounds.midX, y: preview.view.bounds.midY, width: 1, height: 1)
                    }
                    preview.present(activityVC, animated: true)
                })

                alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

                if let popover = alert.popoverPresentationController {
                    popover.sourceView = preview.view
                    popover.sourceRect = CGRect(x: preview.view.bounds.midX, y: preview.view.bounds.midY, width: 1, height: 1)
                }

                preview.present(alert, animated: true)
            }
        )

        navigationController?.pushViewController(previewVC, animated: true)
    }

    private func presentCaptureFlow() {
        let storyboard = UIStoryboard(name: "ScrapbookScreens", bundle: nil)
        guard let scrapbookVC = storyboard.instantiateViewController(
            withIdentifier: "captureScrapbook"
        ) as? ScrapbookViewController else {
            return
        }

        let nav = UINavigationController(rootViewController: scrapbookVC)
        nav.modalPresentationStyle = .overFullScreen
        nav.setNavigationBarHidden(true, animated: false)
        nav.view.backgroundColor = .clear
        nav.modalTransitionStyle = .crossDissolve
        present(nav, animated: true)
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (collectionView.bounds.width - 48) / 2
        return CGSize(width: width, height: width * 1.3)
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {
        UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat { 16 }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat { 16 }
}
