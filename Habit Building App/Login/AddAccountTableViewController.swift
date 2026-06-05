import UIKit
import FirebaseAuth

final class AddAccountTableViewController: UITableViewController {

    private let dobLabelIndexPath = IndexPath(row: 3, section: 0)
    private let dobPickerIndexPath = IndexPath(row: 4, section: 0)
    private let childDOBLabelIndexPath = IndexPath(row: 2, section: 2)
    private let childDOBPickerIndexPath = IndexPath(row: 3, section: 2)

    @IBOutlet private weak var DOBDateLabel: UILabel!
    @IBOutlet private weak var DOBDatePicker: UIDatePicker!
    @IBOutlet private weak var childDOBLabel: UILabel!
    @IBOutlet private weak var childDOBDatePicker: UIDatePicker!
    @IBOutlet private weak var NameTextField: UITextField!
    @IBOutlet private weak var passwordTextField: UITextField!
    @IBOutlet private weak var emailTextField: UITextField!
    @IBOutlet private weak var genderTextField: UITextField!
    @IBOutlet private weak var childGenderTextField: UITextField!
    @IBOutlet private weak var stepperLabel: UILabel!
    @IBOutlet private weak var childStepper: UIStepper!
    @IBOutlet private weak var childNameTextField: UITextField!

    private var numberOfChildren = 0
    private var isDOBDatePickerVisible = false
    private var isChildDOBPickerVisible = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        tableView.backgroundColor = .systemBackground
        tableView.separatorStyle = .none
        configureUI()
        configureDatePickers()
        setupKeyboardDismiss()
        setupGestures()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        configureNavigationBackground(backgroundColor: .systemBackground)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        configureNavigationBackground(backgroundColor: AppTheme.background)
    }

    override func tableView(
        _ tableView: UITableView,
        heightForRowAt indexPath: IndexPath
    ) -> CGFloat {
        if indexPath == dobPickerIndexPath {
            return isDOBDatePickerVisible ? 300 : 0
        }

        if indexPath == childDOBPickerIndexPath {
            return isChildDOBPickerVisible ? 300 : 0
        }

        if indexPath.section == 2 && numberOfChildren == 0 {
            return 0
        }

        return UITableView.automaticDimension
    }

    override func tableView(
        _ tableView: UITableView,
        estimatedHeightForRowAt indexPath: IndexPath
    ) -> CGFloat {
        if indexPath == dobPickerIndexPath || indexPath == childDOBPickerIndexPath {
            return 300
        }

        return UITableView.automaticDimension
    }

    override func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        .leastNormalMagnitude
    }

    override func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        .leastNormalMagnitude
    }

    override func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        cell.backgroundColor = .systemBackground
        cell.contentView.backgroundColor = .systemBackground
    }

    private func configureNavigationBackground(backgroundColor: UIColor) {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = backgroundColor
        appearance.shadowColor = .clear
        appearance.titleTextAttributes = [.foregroundColor: AppTheme.darkGreen]

        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.compactAppearance = appearance
        navigationController?.navigationBar.backgroundColor = backgroundColor
        navigationController?.navigationBar.barTintColor = backgroundColor
    }

    private func configureUI() {
        emailTextField.keyboardType = .emailAddress
        emailTextField.autocapitalizationType = .none
        stepperLabel.text = "0"
        DOBDateLabel.text = "Select your DOB"
        childDOBLabel.text = "Select Child DOB"
        DOBDatePicker.isHidden = true
        childDOBDatePicker.isHidden = true
        
        // Force right alignment so they align properly on the trailing edge
        DOBDateLabel.textAlignment = .right
        childDOBLabel.textAlignment = .right
        genderTextField.textAlignment = .right
        childGenderTextField.textAlignment = .right
        
        // Set up password visibility eye button
        passwordTextField.isSecureTextEntry = true
        let eyeButton = UIButton(type: .system)
        eyeButton.setImage(UIImage(systemName: "eye.slash"), for: .normal)
        eyeButton.tintColor = .systemGray
        eyeButton.frame = CGRect(x: 0, y: 0, width: 30, height: 30)
        eyeButton.addTarget(self, action: #selector(togglePasswordVisibility(_:)), for: .touchUpInside)
        
        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: 38, height: 30))
        containerView.addSubview(eyeButton)
        
        passwordTextField.rightView = containerView
        passwordTextField.rightViewMode = .always
    }

    private func configureDatePickers() {
        configureParentDatePicker()
        configureChildDatePicker()
    }

    private func configureParentDatePicker() {
        let calendar = Calendar.current
        let minDate = calendar.date(from: DateComponents(year: 1995, month: 1, day: 1))
        let maxDate = calendar.date(from: DateComponents(year: 2003, month: 12, day: 31))

        DOBDatePicker.minimumDate = minDate
        DOBDatePicker.maximumDate = maxDate
        DOBDatePicker.date = maxDate!
    }

    private func configureChildDatePicker() {
        let calendar = Calendar.current
        let minDate = calendar.date(from: DateComponents(year: 2006, month: 1, day: 1))
        let maxDate = calendar.date(from: DateComponents(year: 2020, month: 12, day: 31))

        childDOBDatePicker.minimumDate = minDate
        childDOBDatePicker.maximumDate = maxDate
        childDOBDatePicker.date = maxDate!
    }

    private func setupKeyboardDismiss() {
        let tapGesture = UITapGestureRecognizer(
            target: self,
            action: #selector(dismissKeyboard)
        )
        view.addGestureRecognizer(tapGesture)
    }

    private func setupGestures() {
        addTapGesture(to: DOBDateLabel, action: #selector(dobTapped))
        addTapGesture(to: childDOBLabel, action: #selector(childDobTapped))
        addTapGesture(to: genderTextField, action: #selector(genderTapped))
        addTapGesture(to: childGenderTextField, action: #selector(childGenderTapped))
    }

    private func addTapGesture(to view: UIView, action: Selector) {
        let tapGesture = UITapGestureRecognizer(target: self, action: action)
        view.isUserInteractionEnabled = true
        view.addGestureRecognizer(tapGesture)
    }

    @IBAction private func saveButtonTapped(_ sender: UIButton) {
        guard let name = NameTextField.text, !name.isEmpty else {
            showAlert(message: "Please enter your full name")
            return
        }

        guard let email = emailTextField.text, !email.isEmpty else {
            showAlert(message: "Please enter your email")
            return
        }

        guard let password = passwordTextField.text, password.count >= 6 else {
            showAlert(message: "Password must be at least 6 characters")
            return
        }

        guard let gender = genderTextField.text, !gender.isEmpty else {
            showAlert(message: "Please select gender")
            return
        }

        guard DOBDateLabel.text != "Select your DOB" else {
            showAlert(message: "Please select your date of birth")
            return
        }

        let childName = childNameTextField.text ?? ""
        let childDob = numberOfChildren > 0 ? childDOBDatePicker.date : nil
        let childGender = childGenderTextField.text ?? ""
        let parentDob = DOBDatePicker.date

        sender.isEnabled = false
        
        AuthManager.shared.signUp(email: email, password: password) { [weak self] result in
            guard let self = self else { return }
            sender.isEnabled = true
            
            switch result {
            case .success(let user):
                // Save locally first
                _ = DatabaseManager.shared.insertUser(
                    email: email,
                    password: password,
                    name: name,
                    dateOfBirth: parentDob,
                    gender: gender,
                    childName: childName,
                    childDateOfBirth: childDob,
                    childGender: childGender,
                    childrenCount: self.numberOfChildren,
                    language: "English"
                )
                
                // Save to Firestore
                FirestoreManager.shared.saveUserProfile(
                    uid: user.uid,
                    email: email,
                    name: name,
                    dob: parentDob,
                    gender: gender,
                    childName: childName,
                    childDob: childDob,
                    childGender: childGender,
                    childrenCount: self.numberOfChildren,
                    language: "English"
                ) { _ in }
                
                UserDefaults.standard.set(name, forKey: "userName")
                UserDefaults.standard.set(childName, forKey: "childName")
                UserDefaults.standard.set(gender, forKey: "parentGender")
                HabitDataModel.shared.setupFirestoreListeners()
                MemoriesManager.shared.setupFirestoreMemoriesListener()
                self.showAccountCreatedAlert()
                
            case .failure(let error):
                // Fallback to local registration if offline or registration failed
                let localSuccess = DatabaseManager.shared.insertUser(
                    email: email,
                    password: password,
                    name: name,
                    dateOfBirth: parentDob,
                    gender: gender,
                    childName: childName,
                    childDateOfBirth: childDob,
                    childGender: childGender,
                    childrenCount: self.numberOfChildren,
                    language: "English"
                )
                
                if localSuccess {
                    UserDefaults.standard.set(name, forKey: "userName")
                    UserDefaults.standard.set(childName, forKey: "childName")
                    UserDefaults.standard.set(gender, forKey: "parentGender")
                    self.showAccountCreatedAlert()
                } else {
                    self.showAlert(message: "Failed to create account: \(error.localizedDescription)")
                }
            }
        }
    }

    @IBAction private func datePickerChanged(_ sender: UIDatePicker) {
        updateParentDateLabel()
    }

    @IBAction private func childDOBChanged(_ sender: UIDatePicker) {
        childDOBLabel.text = sender.date.formatted(date: .abbreviated, time: .omitted)
    }

    @IBAction private func stepperValueChanged(_ sender: UIStepper) {
        numberOfChildren = Int(sender.value)
        stepperLabel.text = "\(numberOfChildren)"
        updateTableRows()
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    @objc private func togglePasswordVisibility(_ sender: UIButton) {
        passwordTextField.isSecureTextEntry.toggle()
        let imageName = passwordTextField.isSecureTextEntry ? "eye.slash" : "eye"
        sender.setImage(UIImage(systemName: imageName), for: .normal)
    }

    @objc private func dobTapped() {
        isDOBDatePickerVisible.toggle()
        DOBDatePicker.isHidden = !isDOBDatePickerVisible
        updateTableRows()
    }

    @objc private func childDobTapped() {
        isChildDOBPickerVisible.toggle()
        childDOBDatePicker.isHidden = !isChildDOBPickerVisible
        updateTableRows()
    }

    @objc private func genderTapped() {
        showGenderSelection(title: "Select Gender") { [weak self] gender in
            self?.genderTextField.text = gender
        }
    }

    @objc private func childGenderTapped() {
        showGenderSelection(title: "Select Child Gender") { [weak self] gender in
            self?.childGenderTextField.text = gender
        }
    }

    private func updateParentDateLabel() {
        DOBDateLabel.text = DOBDatePicker.date.formatted(date: .abbreviated, time: .omitted)
    }

    private func updateTableRows() {
        tableView.beginUpdates()
        tableView.endUpdates()
    }

    private func showGenderSelection(title: String, selectionHandler: @escaping (String) -> Void) {
        let alert = UIAlertController(title: title, message: nil, preferredStyle: .actionSheet)

        ["Male", "Female", "Other"].forEach { gender in
            alert.addAction(UIAlertAction(title: gender, style: .default) { _ in
                selectionHandler(gender)
            })
        }

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    private func showAccountCreatedAlert() {
        let alert = UIAlertController(
            title: "Success",
            message: "Account created successfully",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })

        present(alert, animated: true)
    }

    private func showAlert(message: String) {
        let alert = UIAlertController(
            title: "Incomplete Details",
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
