//
//  PreviewViewController.swift
//  chooseTemplate
//
//  Created by GEU on 24/03/26.
//

import UIKit

class PreviewViewController: UIViewController {
    @IBOutlet weak var previewImageView: UIImageView!
    @IBOutlet weak var segmentControl: UISegmentedControl!
    @IBOutlet weak var backButton: UIButton!
    
    var previewImage: UIImage?
    var imageGenerator: ((Bool) -> UIImage)?
    var onSave: ((Bool) -> Void)?

    private lazy var programmaticBackButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(weight: .bold)
        let img = UIImage(systemName: "chevron.left", withConfiguration: config)
        btn.setImage(img, for: .normal)
        btn.tintColor = .black
        btn.backgroundColor = .white
        btn.layer.cornerRadius = 22
        btn.layer.shadowColor = UIColor.black.cgColor
        btn.layer.shadowOpacity = 0.08
        btn.layer.shadowOffset = CGSize(width: 0, height: 2)
        btn.layer.shadowRadius = 8
        btn.layer.masksToBounds = false
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.addTarget(self, action: #selector(backTapped(_:)), for: .touchUpInside)
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        previewImageView.image = previewImage
        
        // Ensure back button is present even if not connected in Storyboard
        view.addSubview(programmaticBackButton)
        NSLayoutConstraint.activate([
            programmaticBackButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            programmaticBackButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            programmaticBackButton.widthAnchor.constraint(equalToConstant: 44),
            programmaticBackButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    @IBAction func segmentChanged(_ sender: Any) {
        let isWeekly = segmentControl.selectedSegmentIndex == 0
        if let newImage = imageGenerator?(isWeekly) {
            previewImageView.image = newImage
        }
    }

    @IBAction func backTapped(_ sender: Any) {
        if let nav = navigationController {
            nav.popViewController(animated: true)
        } else {
            dismiss(animated: true, completion: nil)
        }
    }

    @IBAction func saveTapped(_ sender: UIButton) {
        guard let image = previewImageView.image else { return }
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        
        let isWeekly = segmentControl.selectedSegmentIndex == 0
        // Trigger the pagination callback!
        onSave?(isWeekly)
        
        let alert = UIAlertController(title: "Saved", message: "Image saved to gallery", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
