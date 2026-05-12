import UIKit

protocol AddCustomActivityDelegate: AnyObject {
    func didAddCustomActivity(_ activity: CollaborativeActivityList)
}

class AddCustomActivityViewController: UIViewController, UITableViewDelegate, UITableViewDataSource, UIImagePickerControllerDelegate, UINavigationControllerDelegate {

    weak var delegate: AddCustomActivityDelegate?

    // Main layout
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let headerView = UIView()
    
    // UI Elements
    private let nameTextField = UITextField()
    private let timeButton = UIButton(type: .system)
    private let ageButton = UIButton(type: .system)
    private let materialsToggle = UISwitch()
    private let materialsTextField = UITextField()
    private let uploadedImageView = UIImageView()
    
    // State
    private var isMaterialsOn = false
    private var uploadedImage: UIImage?
    private var selectedTime: String?
    private var selectedAge: String?
    
    // Colors
    private let pillBackgroundColor = AppTheme.softGreenBackground
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupInputs()
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    private func setupUI() {
        view.backgroundColor = AppTheme.background
        
        // Header
        setupHeader()
        
        // TableView
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = AppTheme.background
        tableView.separatorColor = AppTheme.cardBorder
        tableView.keyboardDismissMode = .onDrag
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 70),
            
            tableView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -100) // Space for bottom toolbar
        ])
        
        setupBottomToolbar()
    }
    
    private func setupHeader() {
        headerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headerView)
        
        let closeButton = UIButton(type: .system)
        closeButton.setImage(UIImage(systemName: "xmark"), for: .normal)
        closeButton.tintColor = AppTheme.darkGreen
        closeButton.backgroundColor = AppTheme.softGreenBackground
        closeButton.layer.cornerRadius = 16
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        
        let titlesStack = UIStackView()
        titlesStack.axis = .vertical
        titlesStack.alignment = .center
        titlesStack.spacing = 4
        titlesStack.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel = UILabel()
        titleLabel.text = "Add New Activity"
        titleLabel.font = .systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = AppTheme.darkGreen
        
        let subtitleLabel = UILabel()
        subtitleLabel.text = "Create a custom activity memory."
        subtitleLabel.font = .systemFont(ofSize: 12)
        subtitleLabel.textColor = AppTheme.mutedText
        
        titlesStack.addArrangedSubview(titleLabel)
        titlesStack.addArrangedSubview(subtitleLabel)
        
        // Checkmark save button
        let saveButton = UIButton(type: .system)
        saveButton.setImage(UIImage(systemName: "checkmark", withConfiguration: UIImage.SymbolConfiguration(weight: .bold)), for: .normal)
        saveButton.tintColor = AppTheme.primaryGreen
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        
        headerView.addSubview(closeButton)
        headerView.addSubview(titlesStack)
        headerView.addSubview(saveButton)
        
        NSLayoutConstraint.activate([
            closeButton.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 20),
            closeButton.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            closeButton.widthAnchor.constraint(equalToConstant: 32),
            closeButton.heightAnchor.constraint(equalToConstant: 32),
            
            titlesStack.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            titlesStack.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            
            saveButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -20),
            saveButton.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            saveButton.widthAnchor.constraint(equalToConstant: 32),
            saveButton.heightAnchor.constraint(equalToConstant: 32)
        ])
    }
    
    private func setupBottomToolbar() {
        let bottomToolbarContainer = UIView()
        bottomToolbarContainer.backgroundColor = .clear
        bottomToolbarContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bottomToolbarContainer)
        
        let pillView = UIView()
        pillView.backgroundColor = AppTheme.cardBackground
        pillView.layer.cornerRadius = 28
        pillView.layer.shadowColor = UIColor.black.cgColor
        pillView.layer.shadowOpacity = 0.08
        pillView.layer.shadowOffset = CGSize(width: 0, height: 4)
        pillView.layer.shadowRadius = 16
        pillView.translatesAutoresizingMaskIntoConstraints = false
        bottomToolbarContainer.addSubview(pillView)
        
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        pillView.addSubview(stack)
        
        let galleryBtn = createIconButton(systemName: "photo.on.rectangle", action: #selector(galleryTapped))
        let cameraBtn = createIconButton(systemName: "camera", action: #selector(cameraTapped))
        
        stack.addArrangedSubview(galleryBtn)
        stack.addArrangedSubview(cameraBtn)
        
        NSLayoutConstraint.activate([
            bottomToolbarContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            bottomToolbarContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomToolbarContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            pillView.centerXAnchor.constraint(equalTo: bottomToolbarContainer.centerXAnchor),
            pillView.topAnchor.constraint(equalTo: bottomToolbarContainer.topAnchor, constant: 16),
            pillView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            pillView.heightAnchor.constraint(equalToConstant: 56),
            
            stack.centerXAnchor.constraint(equalTo: pillView.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: pillView.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: pillView.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: pillView.trailingAnchor, constant: -24)
        ])
    }
    
    private func createIconButton(systemName: String, action: Selector) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: systemName), for: .normal)
        btn.tintColor = AppTheme.darkGreen
        btn.backgroundColor = pillBackgroundColor
        btn.layer.cornerRadius = 14
        btn.widthAnchor.constraint(equalToConstant: 44).isActive = true
        btn.heightAnchor.constraint(equalToConstant: 44).isActive = true
        btn.addTarget(self, action: action, for: .touchUpInside)
        return btn
    }
    
    private func setupInputs() {
        nameTextField.placeholder = "e.g. Story Time"
        nameTextField.textAlignment = .right
        nameTextField.font = .systemFont(ofSize: 14)
        nameTextField.tintColor = AppTheme.darkGreen
        
        setupMenuButton(timeButton, placeholder: "Select time", options: ["5 min", "10 min", "15 min", "30 min", "45 min+"]) { [weak self] value in
            self?.selectedTime = value
        }
        setupMenuButton(ageButton, placeholder: "Select age", options: ["4+ yrs", "5+ yrs", "6+ yrs", "7+ yrs", "8+ yrs"]) { [weak self] value in
            self?.selectedAge = value
        }
        
        materialsToggle.onTintColor = AppTheme.primaryGreen
        materialsToggle.addTarget(self, action: #selector(materialsToggled), for: .valueChanged)
        
        materialsTextField.placeholder = "e.g. Paper, Glue"
        materialsTextField.font = .systemFont(ofSize: 14)
        materialsTextField.tintColor = AppTheme.darkGreen
        
        uploadedImageView.contentMode = .scaleAspectFill
        uploadedImageView.clipsToBounds = true
        uploadedImageView.layer.cornerRadius = 12
    }
    
    private func setupMenuButton(
        _ button: UIButton,
        placeholder: String,
        options: [String],
        onSelect: @escaping (String) -> Void
    ) {
        button.setTitle(placeholder + "  ", for: .normal)
        button.setTitleColor(.secondaryLabel, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14)
        let config = UIImage.SymbolConfiguration(pointSize: 12, weight: .regular)
        button.setImage(UIImage(systemName: "chevron.up.chevron.down", withConfiguration: config), for: .normal)
        button.semanticContentAttribute = .forceRightToLeft
        button.tintColor = AppTheme.darkGreen
        
        var actions: [UIAction] = []
        for option in options {
            actions.append(UIAction(title: option) { _ in
                onSelect(option)
                button.setTitle(option + "  ", for: .normal)
                button.setTitleColor(AppTheme.darkGreen, for: .normal)
            })
        }
        button.menu = UIMenu(title: "", children: actions)
        button.showsMenuAsPrimaryAction = true
        button.sizeToFit()
    }
    
    // MARK: - Actions
    
    @objc private func cancelTapped() {
        dismiss(animated: true)
    }

    @objc private func saveTapped() {
        guard let name = nameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty,
              let timeStr = selectedTime,
              let ageStr = selectedAge,
              !isMaterialsOn || materialsTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false else {
            showMissingFieldsAlert()
            return
        }

        let needsMats = isMaterialsOn
        let matLabel = isMaterialsOn
            ? (materialsTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "Materials Required")
            : "No materials needed"
        
        let duration = Int(timeStr.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()) ?? 15
        let age = Int(ageStr.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()) ?? 4
        
        var imageName = "default_custom"
        if let img = uploadedImage {
            let id = UUID().uuidString
            imageName = "\(id).jpg"
            if let data = img.jpegData(compressionQuality: 0.8),
               let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
                let url = docs.appendingPathComponent(imageName)
                try? data.write(to: url)
            }
        }
        
        let activity = CollaborativeActivityList(
            id: UUID(),
            title: name,
            description: "A custom family activity made for your child.",
            activityImage: imageName,
            durationMinutes: duration,
            preferredAge: age,
            materialsLabel: matLabel,
            needsMaterials: needsMats,
            steps: [],
            customBenefits: nil
        )
        
        delegate?.didAddCustomActivity(activity)
        dismiss(animated: true)
    }

    private func showMissingFieldsAlert() {
        let alert = UIAlertController(
            title: "Please fill all fields",
            message: "Add a name, time, age, and material (if required) before saving.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    @objc private func materialsToggled(_ sender: UISwitch) {
        isMaterialsOn = sender.isOn
        if isMaterialsOn {
            tableView.insertRows(at: [IndexPath(row: 1, section: 1)], with: .fade)
        } else {
            materialsTextField.resignFirstResponder()
            tableView.deleteRows(at: [IndexPath(row: 1, section: 1)], with: .fade)
        }
    }
    
    @objc private func galleryTapped() {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .photoLibrary
        present(picker, animated: true)
    }
    
    @objc private func cameraTapped() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else { return }
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .camera
        present(picker, animated: true)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true)
        if let image = info[.originalImage] as? UIImage {
            uploadedImage = image
            showImagePreview(image)
        }
    }
    
    private func showImagePreview(_ image: UIImage) {
        let header = UIView(frame: CGRect(x: 0, y: 0, width: tableView.bounds.width, height: 220))
        uploadedImageView.frame = CGRect(x: 20, y: 16, width: header.bounds.width - 40, height: 188)
        uploadedImageView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        uploadedImageView.image = image
        header.addSubview(uploadedImageView)
        
        tableView.tableHeaderView = header
    }
    
    // MARK: - Table View Data Source
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0: return 3 // Name, Time, Age
        case 1: return isMaterialsOn ? 2 : 1 // Toggle, [Field]
        default: return 0
        }
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch section {
        case 0: return "Basic Details"
        case 1: return "Materials"
        default: return nil
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .value1, reuseIdentifier: nil)
        cell.selectionStyle = .none
        cell.textLabel?.font = .systemFont(ofSize: 14)
        cell.textLabel?.textColor = .label
        cell.backgroundColor = AppTheme.cardBackground
        
        switch indexPath.section {
        case 0:
            if indexPath.row == 0 {
                cell.textLabel?.text = "Name"
                nameTextField.translatesAutoresizingMaskIntoConstraints = false
                cell.contentView.addSubview(nameTextField)
                NSLayoutConstraint.activate([
                    nameTextField.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -16),
                    nameTextField.centerYAnchor.constraint(equalTo: cell.contentView.centerYAnchor),
                    nameTextField.widthAnchor.constraint(equalToConstant: 200)
                ])
            } else if indexPath.row == 1 {
                cell.textLabel?.text = "Time"
                timeButton.sizeToFit()
                cell.accessoryView = timeButton
            } else {
                cell.textLabel?.text = "Age"
                ageButton.sizeToFit()
                cell.accessoryView = ageButton
            }
            
        case 1:
            if indexPath.row == 0 {
                cell.textLabel?.text = "Requires Materials"
                cell.accessoryView = materialsToggle
            } else {
                materialsTextField.translatesAutoresizingMaskIntoConstraints = false
                cell.contentView.addSubview(materialsTextField)
                NSLayoutConstraint.activate([
                    materialsTextField.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 16),
                    materialsTextField.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -16),
                    materialsTextField.centerYAnchor.constraint(equalTo: cell.contentView.centerYAnchor)
                ])
            }
            
        default:
            break
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 50 // Standard rows
    }

    func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int) {
        guard let header = view as? UITableViewHeaderFooterView else { return }
        header.textLabel?.textColor = AppTheme.darkGreen
        header.textLabel?.font = .systemFont(ofSize: 18, weight: .bold)
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}
