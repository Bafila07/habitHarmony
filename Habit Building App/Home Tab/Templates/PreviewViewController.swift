//
//  PreviewViewController.swift
//  chooseTemplate
//
//  Created by GEU on 24/03/26.
//

import UIKit

class PreviewViewController: UIViewController {
    @IBOutlet weak var previewImageView: UIImageView!
    
    var previewImage: UIImage?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        previewImageView.image = previewImage
    }
    @IBAction func saveTapped(_ sender: UIButton) {
        guard let image = previewImage else { return }
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        
        let alert = UIAlertController(title: "Saved",
                                      message: "Image saved to gallery",
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))        
        present(alert, animated: true)
    }
   
}
