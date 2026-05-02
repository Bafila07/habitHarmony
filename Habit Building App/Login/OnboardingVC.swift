//
//  OnboardingContentVC.swift
//  habitSignIn
//
//  Created by GEU on 27/03/26.
//

import UIKit

class OnboardingVC: UIViewController, UIPageViewControllerDataSource, UIPageViewControllerDelegate {

    var pageVC: UIPageViewController!
    var pages = [UIViewController]()

    private let pageControl = UIPageControl()
    private let actionButton = UIButton(type: .system)
    private var actionBtnWidthConstraint: NSLayoutConstraint?

    override func viewDidLoad() {
        super.viewDidLoad()

        // Load PageViewController
        guard let pageVC = storyboard?.instantiateViewController(withIdentifier: "OnboardingPageVC") as? UIPageViewController else {
            print("PageVC not found")
            return
        }

        self.pageVC = pageVC

        pageVC.dataSource = self
        pageVC.delegate = self

        // Load screens
        guard let screen1 = storyboard?.instantiateViewController(withIdentifier: "screen1"),
              let screen2 = storyboard?.instantiateViewController(withIdentifier: "screen2"),
              let screen3 = storyboard?.instantiateViewController(withIdentifier: "screen3")
                else {
            print("Screens not found")
            return
        }

        pages = [screen1,screen2,screen3]

        // Set first screen
        pageVC.setViewControllers([pages[0]], direction: .forward, animated: true)

        // Add PageVC inside OnboardingVC
        addChild(pageVC)
        view.addSubview(pageVC.view)
        pageVC.view.frame = view.bounds
        pageVC.didMove(toParent: self)
        
        setupBottomControls()
    }
  
    // MARK: Swipe Logic

    func pageViewController(_ pageViewController: UIPageViewController,
                           viewControllerBefore viewController: UIViewController) -> UIViewController? {

        guard let index = pages.firstIndex(of: viewController), index > 0 else {
            return nil
        }
        return pages[index - 1]
    }

    func pageViewController(_ pageViewController: UIPageViewController,
                           viewControllerAfter viewController: UIViewController) -> UIViewController? {

        guard let index = pages.firstIndex(of: viewController), index < pages.count - 1 else {
            return nil
        }
        return pages[index + 1]
    }

    func pageViewController(_ pageViewController: UIPageViewController, didFinishAnimating finished: Bool, previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
        if completed, let currentVC = pageViewController.viewControllers?.first, let index = pages.firstIndex(of: currentVC) {
            updateControls(for: index)
        }
    }

    private func setupBottomControls() {
        pageControl.numberOfPages = pages.count
        pageControl.currentPage = 0
        pageControl.currentPageIndicatorTintColor = UIColor(red: 167/255, green: 110/255, blue: 243/255, alpha: 1)
        pageControl.pageIndicatorTintColor = UIColor(red: 230/255, green: 215/255, blue: 250/255, alpha: 1)
        pageControl.translatesAutoresizingMaskIntoConstraints = false
        pageControl.isUserInteractionEnabled = false

        actionButton.translatesAutoresizingMaskIntoConstraints = false
        actionButton.layer.cornerRadius = 25
        actionButton.addTarget(self, action: #selector(actionButtonTapped), for: .touchUpInside)

        view.addSubview(pageControl)
        view.addSubview(actionButton)

        let wConstraint = actionButton.widthAnchor.constraint(equalToConstant: 100)
        actionBtnWidthConstraint = wConstraint

        NSLayoutConstraint.activate([
            actionButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            actionButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            wConstraint,
            actionButton.heightAnchor.constraint(equalToConstant: 50),

            pageControl.bottomAnchor.constraint(equalTo: actionButton.topAnchor, constant: -20),
            pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
        
        updateControls(for: 0)
    }

    @objc private func actionButtonTapped() {
        UserDefaults.standard.set(true, forKey: "hasSeenOnboarding")
        goToLogin()
    }

    private func goToLogin() {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = scene.windows.first else {
            return
        }
        let storyboard = UIStoryboard(name: "LoginScreens", bundle: nil)
        let navVC = storyboard.instantiateViewController(withIdentifier: "LoginNavVC")
        window.rootViewController = navVC
        window.makeKeyAndVisible()
    }

    private func updateControls(for index: Int) {
        pageControl.currentPage = index
        if index == pages.count - 1 {
            actionButton.setTitle("Let's get started", for: .normal)
            actionButton.backgroundColor = UIColor(red: 204/255, green: 153/255, blue: 255/255, alpha: 1)
            actionButton.setTitleColor(.white, for: .normal)
            actionButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
            actionBtnWidthConstraint?.constant = 200
        } else {
            actionButton.setTitle("Skip", for: .normal)
            actionButton.backgroundColor = .clear
            actionButton.setTitleColor(.darkGray, for: .normal)
            actionButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .regular)
            actionBtnWidthConstraint?.constant = 100
        }
    }
}
