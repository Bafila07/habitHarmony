import UIKit

class SaveMemoryPreviewViewController: UIViewController {

    private let imageToSave: UIImage
    var onSaveSuccess: (() -> Void)?

    private let imageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [UIColor.clear.cgColor, UIColor.black.withAlphaComponent(0.6).cgColor]
        layer.locations = [0.0, 1.0]
        return layer
    }()

    private let topGradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [UIColor.black.withAlphaComponent(0.4).cgColor, UIColor.clear.cgColor]
        layer.locations = [0.0, 1.0]
        return layer
    }()

    // Top Controls
    private let backButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .semibold)
        btn.setImage(UIImage(systemName: "arrow.left", withConfiguration: config), for: .normal)
        btn.tintColor = .white
        btn.backgroundColor = UIColor.white.withAlphaComponent(0.25)
        btn.layer.cornerRadius = 22
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let textFormatButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Aa", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        btn.tintColor = .white
        btn.backgroundColor = UIColor.white.withAlphaComponent(0.25)
        btn.layer.cornerRadius = 22
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    // Bottom Controls
    private let bottomContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let captionContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        view.layer.cornerRadius = 24
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let captionTextField: UITextField = {
        let tf = UITextField()
        tf.attributedPlaceholder = NSAttributedString(
            string: "Add a caption...",
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.white.withAlphaComponent(0.7)]
        )
        tf.textColor = .white
        tf.font = UIFont.systemFont(ofSize: 16)
        tf.returnKeyType = .done
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let smileyImageView: UIImageView = {
        let iv = UIImageView(image: UIImage(systemName: "face.smiling"))
        iv.tintColor = .white
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let saveButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Save to Memories", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .bold)
        btn.backgroundColor = AppTheme.primaryGreen
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 16
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private var bottomConstraint: NSLayoutConstraint!

    init(image: UIImage) {
        self.imageToSave = image
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupUI()
        setupKeyboardObservers()
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
        captionTextField.delegate = self
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = CGRect(x: 0, y: view.bounds.height - 300, width: view.bounds.width, height: 300)
        topGradientLayer.frame = CGRect(x: 0, y: 0, width: view.bounds.width, height: 150)
    }

    private func setupUI() {
        imageView.image = imageToSave
        view.addSubview(imageView)
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: view.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        view.layer.addSublayer(topGradientLayer)
        view.layer.addSublayer(gradientLayer)

        view.addSubview(backButton)
        view.addSubview(textFormatButton)
        view.addSubview(bottomContainerView)

        bottomContainerView.addSubview(captionContainerView)
        bottomContainerView.addSubview(saveButton)

        captionContainerView.addSubview(captionTextField)
        captionContainerView.addSubview(smileyImageView)

        bottomConstraint = bottomContainerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)

        NSLayoutConstraint.activate([
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),

            textFormatButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            textFormatButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            textFormatButton.widthAnchor.constraint(equalToConstant: 44),
            textFormatButton.heightAnchor.constraint(equalToConstant: 44),

            bottomContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomConstraint,

            saveButton.bottomAnchor.constraint(equalTo: bottomContainerView.bottomAnchor),
            saveButton.leadingAnchor.constraint(equalTo: bottomContainerView.leadingAnchor, constant: 16),
            saveButton.trailingAnchor.constraint(equalTo: bottomContainerView.trailingAnchor, constant: -16),
            saveButton.heightAnchor.constraint(equalToConstant: 56),

            captionContainerView.bottomAnchor.constraint(equalTo: saveButton.topAnchor, constant: -16),
            captionContainerView.leadingAnchor.constraint(equalTo: bottomContainerView.leadingAnchor, constant: 16),
            captionContainerView.trailingAnchor.constraint(equalTo: bottomContainerView.trailingAnchor, constant: -16),
            captionContainerView.heightAnchor.constraint(equalToConstant: 54),
            captionContainerView.topAnchor.constraint(equalTo: bottomContainerView.topAnchor),

            smileyImageView.trailingAnchor.constraint(equalTo: captionContainerView.trailingAnchor, constant: -16),
            smileyImageView.centerYAnchor.constraint(equalTo: captionContainerView.centerYAnchor),
            smileyImageView.widthAnchor.constraint(equalToConstant: 24),
            smileyImageView.heightAnchor.constraint(equalToConstant: 24),

            captionTextField.leadingAnchor.constraint(equalTo: captionContainerView.leadingAnchor, constant: 20),
            captionTextField.trailingAnchor.constraint(equalTo: smileyImageView.leadingAnchor, constant: -12),
            captionTextField.centerYAnchor.constraint(equalTo: captionContainerView.centerYAnchor)
        ])

        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
        textFormatButton.addTarget(self, action: #selector(textFormatTapped), for: .touchUpInside)
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
    }

    private func setupKeyboardObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    @objc private func keyboardWillShow(notification: NSNotification) {
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            let safeAreaBottom = view.safeAreaInsets.bottom
            bottomConstraint.constant = -keyboardSize.height + safeAreaBottom - 16
            UIView.animate(withDuration: 0.3) {
                self.view.layoutIfNeeded()
            }
        }
    }

    @objc private func keyboardWillHide(notification: NSNotification) {
        bottomConstraint.constant = -16
        UIView.animate(withDuration: 0.3) {
            self.view.layoutIfNeeded()
        }
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    @objc private func backTapped() {
        dismiss(animated: true)
    }

    @objc private func textFormatTapped() {
        captionTextField.becomeFirstResponder()
    }

    @objc private func saveTapped() {
        guard let imageData = imageToSave.jpegData(compressionQuality: 0.85) else { return }
        
        let caption = captionTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let title = caption.isEmpty ? "Untitled Moment" : caption

        let memory = MemoryModel(
            id: UUID(),
            title: title,
            tag: "",
            details: "",
            date: Date(),
            imageData: imageData,
            source: .collaborativeCapture
        )
        MemoriesManager.shared.save(memory: memory)
        
        onSaveSuccess?()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

extension SaveMemoryPreviewViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
