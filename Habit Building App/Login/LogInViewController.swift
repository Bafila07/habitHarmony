import UIKit
import FirebaseAuth

final class LogInViewController: UIViewController {
 
    @IBOutlet private weak var emailTextField: UITextField!
    @IBOutlet private weak var passwordTextField: UITextField!
    @IBOutlet private weak var logInButton: UIButton!
    @IBOutlet private weak var eyeButton: UIButton!
    @IBOutlet private weak var forgotPasswordButton: UIButton!
    @IBOutlet private weak var createNewAccountButton: UIButton!

    private var canPerformLoginSegue = false

    private var loginButtonColor: UIColor {
        logInButton.configuration?.baseBackgroundColor ?? AppTheme.darkGreen
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
    
    private func configureUI() {
        view.backgroundColor = loginButtonColor
        passwordTextField.isSecureTextEntry = true
        updateEyeIcon()
    }
    
    @IBAction private func togglePasswordVisibility(_ sender: UIButton) {
        passwordTextField.isSecureTextEntry.toggle()
        updateEyeIcon()
    }

    @IBAction func loginTapped(_ sender: UIButton) {
        canPerformLoginSegue = false

        let email = emailTextField.text ?? ""
        let password = passwordTextField.text ?? ""

        if email.isEmpty || password.isEmpty {
            showAlert(message: "Please fill all fields")
            return
        }

        logInButton.isEnabled = false
        
        AuthManager.shared.logIn(email: email, password: password) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let user):
                // Download profile & sync habits from Firestore
                FirestoreManager.shared.fetchUserProfile(uid: user.uid) { profile in
                    if let profile = profile {
                        _ = DatabaseManager.shared.insertUser(
                            email: profile.email,
                            password: password,
                            name: profile.name,
                            dateOfBirth: profile.dateOfBirth,
                            gender: profile.gender,
                            childName: profile.childName,
                            childDateOfBirth: profile.childDateOfBirth,
                            childGender: profile.childGender,
                            childrenCount: profile.childrenCount,
                            language: profile.language
                        )
                        UserDefaults.standard.set(profile.name, forKey: "userName")
                        UserDefaults.standard.set(profile.childName, forKey: "childName")
                        UserDefaults.standard.set(profile.gender, forKey: "parentGender")
                    }
                    
                    FirestoreManager.shared.downloadAndMergeHabits(userId: user.uid) {
                        HabitDataModel.shared.setupFirestoreListeners()
                        MemoriesManager.shared.setupFirestoreMemoriesListener()
                        self.logInButton.isEnabled = true
                        UserDefaults.standard.set(true, forKey: "isLoggedIn")
                        self.canPerformLoginSegue = true

                        let mainStoryboard = UIStoryboard(name: "Main", bundle: nil)
                        let mainViewController = mainStoryboard.instantiateViewController(withIdentifier: "login_to_main")
                        self.view.window?.rootViewController = mainViewController
                        self.view.window?.makeKeyAndVisible()
                    }
                }
                
            case .failure(let error):
                // Offline or login error fallback: check local SQLite database
                let isValidLocal = DatabaseManager.shared.validateUser(email: email, password: password)
                self.logInButton.isEnabled = true
                
                if isValidLocal {
                    UserDefaults.standard.set(true, forKey: "isLoggedIn")
                    self.canPerformLoginSegue = true

                    let mainStoryboard = UIStoryboard(name: "Main", bundle: nil)
                    let mainViewController = mainStoryboard.instantiateViewController(withIdentifier: "login_to_main")
                    self.view.window?.rootViewController = mainViewController
                    self.view.window?.makeKeyAndVisible()
                } else {
                    self.showAlert(message: "Login failed: \(error.localizedDescription)")
                }
            }
        }
    }

    override func shouldPerformSegue(withIdentifier identifier: String, sender: Any?) -> Bool {
        guard sender as? UIButton === logInButton else { return true }
        return canPerformLoginSegue
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        canPerformLoginSegue = false
    }

    @IBAction private func forgotPasswordTapped(_ sender: UIButton) {
        // Storyboard segue handles navigation.
    }
    private func updateEyeIcon() {
        let imageName = passwordTextField.isSecureTextEntry ? "eye.slash" : "eye"
        eyeButton.setImage(UIImage(systemName: imageName), for: .normal)
    }

    private func showAlert(title: String = "Error", message: String) {
        let alert = UIAlertController(title: title,
                                      message: message,
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
