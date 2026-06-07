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
    @IBOutlet private weak var pageControl: UIPageControl?
    @IBOutlet private weak var previousPageButton: UIButton?
    @IBOutlet private weak var nextPageButton: UIButton?
    
    var previewImage: UIImage?
    var imageGenerator: ((Bool, Int) -> UIImage)?
    var pageCountProvider: ((Bool) -> Int)?
    var dateRangeProvider: ((Bool, Int) -> String)?
    var onSave: ((Bool) -> Void)?

    private var weeklyPageIndex = 0
    private var monthlyPageIndex = 0

    private let dateRangeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        label.textColor = AppTheme.darkGreen
        label.textAlignment = .center
        label.backgroundColor = AppTheme.primaryGreen.withAlphaComponent(0.14)
        label.layer.cornerRadius = 10
        label.clipsToBounds = true
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.78
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private lazy var programmaticBackButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(weight: .bold)
        let img = UIImage(systemName: "chevron.left", withConfiguration: config)
        btn.setImage(img, for: .normal)
        btn.tintColor = AppTheme.darkGreen
        btn.backgroundColor = AppTheme.cardBackground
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
        
        view.backgroundColor = AppTheme.background
        previewImageView.backgroundColor = AppTheme.background
        styleSegmentControl()
        styleStoryboardButtons()
        setupDateRangeLabel()
        setupPagingControls()
        setupSwipePaging()
        renderCurrentPage()
        
        // Ensure back button is present even if not connected in Storyboard
        view.addSubview(programmaticBackButton)
        NSLayoutConstraint.activate([
            programmaticBackButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            programmaticBackButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            programmaticBackButton.widthAnchor.constraint(equalToConstant: 44),
            programmaticBackButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    private func styleSegmentControl() {
        segmentControl.selectedSegmentTintColor = AppTheme.cardBackground
        segmentControl.backgroundColor = AppTheme.cardBorder.withAlphaComponent(0.55)
        segmentControl.setTitleTextAttributes([
            .foregroundColor: AppTheme.darkGreen,
            .font: UIFont.systemFont(ofSize: 14, weight: .semibold)
        ], for: .selected)
        segmentControl.setTitleTextAttributes([
            .foregroundColor: UIColor.label,
            .font: UIFont.systemFont(ofSize: 14, weight: .medium)
        ], for: .normal)
    }

    private func styleStoryboardButtons() {
        for button in view.subviews.compactMap({ $0 as? UIButton }) where button !== programmaticBackButton {
            button.tintColor = AppTheme.darkGreen
            button.backgroundColor = AppTheme.primaryGreen.withAlphaComponent(0.14)
            button.layer.cornerRadius = 26
            button.setTitleColor(AppTheme.darkGreen, for: .normal)
        }
        backButton?.isHidden = true
    }

    private func setupDateRangeLabel() {
        view.addSubview(dateRangeLabel)

        NSLayoutConstraint.activate([
            dateRangeLabel.topAnchor.constraint(equalTo: segmentControl.bottomAnchor, constant: 8),
            dateRangeLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            dateRangeLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 28),
            dateRangeLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -28),
            dateRangeLabel.heightAnchor.constraint(equalToConstant: 24)
        ])
    }

    private func setupPagingControls() {
        pageControl?.pageIndicatorTintColor = AppTheme.cardBorder
        pageControl?.currentPageIndicatorTintColor = AppTheme.darkGreen

        stylePagingButton(previousPageButton, imageName: "chevron.left")
        stylePagingButton(nextPageButton, imageName: "chevron.right")
    }

    private func stylePagingButton(_ button: UIButton?, imageName: String) {
        let config = UIImage.SymbolConfiguration(pointSize: 15, weight: .bold)
        button?.setImage(UIImage(systemName: imageName, withConfiguration: config), for: .normal)
        button?.tintColor = AppTheme.darkGreen
        button?.backgroundColor = AppTheme.cardBackground
        button?.layer.cornerRadius = 18
        button?.layer.borderWidth = 1
        button?.layer.borderColor = AppTheme.cardBorder.cgColor
    }

    private func setupSwipePaging() {
        previewImageView.isUserInteractionEnabled = true

        let leftSwipe = UISwipeGestureRecognizer(target: self, action: #selector(handleTemplateSwipe(_:)))
        leftSwipe.direction = .left

        let rightSwipe = UISwipeGestureRecognizer(target: self, action: #selector(handleTemplateSwipe(_:)))
        rightSwipe.direction = .right

        previewImageView.addGestureRecognizer(leftSwipe)
        previewImageView.addGestureRecognizer(rightSwipe)
    }

    private var isWeeklyMode: Bool {
        segmentControl.selectedSegmentIndex == 0
    }

    private var currentPageIndex: Int {
        get { isWeeklyMode ? weeklyPageIndex : monthlyPageIndex }
        set {
            if isWeeklyMode {
                weeklyPageIndex = newValue
            } else {
                monthlyPageIndex = newValue
            }
        }
    }

    private func renderCurrentPage() {
        let pageCount = max(pageCountProvider?(isWeeklyMode) ?? 1, 1)
        if currentPageIndex >= pageCount {
            currentPageIndex = max(pageCount - 1, 0)
        }

        pageControl?.numberOfPages = pageCount
        pageControl?.currentPage = currentPageIndex
        pageControl?.isHidden = pageCount <= 1

        previousPageButton?.isHidden = pageCount <= 1
        nextPageButton?.isHidden = pageCount <= 1
        previousPageButton?.isEnabled = currentPageIndex > 0
        nextPageButton?.isEnabled = currentPageIndex < pageCount - 1
        previousPageButton?.alpha = previousPageButton?.isEnabled == true ? 1 : 0.35
        nextPageButton?.alpha = nextPageButton?.isEnabled == true ? 1 : 0.35

        if let newImage = imageGenerator?(isWeeklyMode, currentPageIndex) {
            previewImageView.image = newImage
        } else {
            previewImageView.image = previewImage
        }

        dateRangeLabel.text = dateRangeProvider?(isWeeklyMode, currentPageIndex)
        dateRangeLabel.isHidden = dateRangeLabel.text?.isEmpty ?? true
    }

    @IBAction func segmentChanged(_ sender: Any) {
        renderCurrentPage()
    }

    @IBAction private func pageControlChanged(_ sender: UIPageControl) {
        currentPageIndex = sender.currentPage
        renderCurrentPage()
    }

    @IBAction private func previousPageTapped(_ sender: UIButton) {
        guard currentPageIndex > 0 else { return }
        currentPageIndex -= 1
        renderCurrentPage()
    }

    @IBAction private func nextPageTapped(_ sender: UIButton) {
        let pageCount = max(pageCountProvider?(isWeeklyMode) ?? 1, 1)
        guard currentPageIndex < pageCount - 1 else { return }
        currentPageIndex += 1
        renderCurrentPage()
    }

    @objc private func handleTemplateSwipe(_ gesture: UISwipeGestureRecognizer) {
        switch gesture.direction {
        case .left:
            nextPageTapped(nextPageButton ?? UIButton(type: .system))
        case .right:
            previousPageTapped(previousPageButton ?? UIButton(type: .system))
        default:
            break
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
        
        onSave?(isWeeklyMode)
        
        let alert = UIAlertController(title: "Saved", message: "Image saved to gallery", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
