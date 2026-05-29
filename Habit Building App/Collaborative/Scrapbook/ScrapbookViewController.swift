import UIKit
import PhotosUI
import Photos
import AVFoundation

struct TemplateConfig {
    let backgroundImage: String
    let slots: [(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, rotation: CGFloat)]
}

enum ScrapbookCollageRenderer {
    static let templateConfigs: [String: TemplateConfig] = [
        "frame1": TemplateConfig(
            backgroundImage: "frame1",
            slots: [
                (0.14, 0.13, 0.47, 0.18, -0.08),
                (0.45, 0.24, 0.40, 0.15, 0.08),
                (0.19, 0.53, 0.44, 0.24, 0.06),
                (0.51, 0.45, 0.25, 0.14, 0.03)
            ]
        ),
        "frame2": TemplateConfig(
            backgroundImage: "frame2",
            slots: [
                (0.14, 0.17, 0.28, 0.22, 0.03),
                (0.59, 0.12, 0.28, 0.21, -0.04),
                (0.14, 0.66, 0.28, 0.22, -0.04),
                (0.57, 0.62, 0.28, 0.22, 0.06)
            ]
        ),
        "frame3": TemplateConfig(
            backgroundImage: "frame3",
            slots: [
                (0.39, 0.186, 0.30, 0.17, 0.03),
                (0.65, 0.395, 0.31, 0.17, -0.05),
                (0.33, 0.58, 0.31, 0.17, -0.03),
                (0.07, 0.79, 0.30, 0.17, 0.05)
            ]
        ),
        "frame4": TemplateConfig(
            backgroundImage: "frame4",
            slots: [
                (0.15, 0.11, 0.37, 0.25, -0.08),
                (0.51, 0.29, 0.36, 0.24, 0.04),
                (0.14, 0.47, 0.37, 0.24, -0.08),
                (0.50, 0.65, 0.36, 0.24, 0.03)
            ]
        ),
        "frame5": TemplateConfig(
            backgroundImage: "frame5",
            slots: [
                (0.21, 0.18, 0.53, 0.31, 0.04),
                (0.16, 0.53, 0.30, 0.30, -0.06),
                (0.53, 0.46, 0.30, 0.30, 0.00)
            ]
        ),
        "frame6": TemplateConfig(
            backgroundImage: "frame6",
            slots: [
                (0.11, 0.14, 0.34, 0.35, -0.03),
                (0.55, 0.21, 0.32, 0.35, 0.06),
                (0.29, 0.58, 0.39, 0.31, -0.05)
            ]
        ),
        "frame7": TemplateConfig(
            backgroundImage: "frame7",
            slots: [
                (0.14, 0.13, 0.44, 0.30, 0.00),
                (0.52, 0.29, 0.36, 0.21, 0.00),
                (0.13, 0.52, 0.38, 0.21, 0.03),
                (0.52, 0.56, 0.35, 0.31, 0.00)
            ]
        ),
        "frame8": TemplateConfig(
            backgroundImage: "frame8",
            slots: [
                (0.48, 0.08, 0.39, 0.31, -0.01),
                (0.12, 0.27, 0.39, 0.32, -0.01),
                (0.49, 0.44, 0.38, 0.32, 0.03),
                (0.14, 0.67, 0.38, 0.23, 0.04)
            ]
        ),
        "frame9": TemplateConfig(
            backgroundImage: "frame9",
            slots: [
                (0.41, 0.11, 0.46, 0.21, 0.04),
                (0.15, 0.24, 0.32, 0.26, -0.11),
                (0.38, 0.45, 0.24, 0.11, 0.04),
                (0.57, 0.51, 0.30, 0.23, 0.13),
                (0.14, 0.69, 0.47, 0.22, -0.06)
            ]
        ),
        "frame10": TemplateConfig(
            backgroundImage: "frame10",
            slots: [
                (0.10, 0.10, 0.41, 0.32, 0.00),
                (0.49, 0.36, 0.36, 0.24, 0.00),
                (0.26, 0.68, 0.47, 0.25, 0.00)
            ]
        ),
        "frame11": TemplateConfig(
            backgroundImage: "frame11",
            slots: [
                (0.17, 0.14, 0.63, 0.28, 0.08),
                (0.18, 0.47, 0.63, 0.28, -0.09)
            ]
        ),
        "frame12": TemplateConfig(
            backgroundImage: "frame12",
            slots: [
                (0.17, 0.13, 0.45, 0.40, 0.00),
                (0.41, 0.63, 0.47, 0.29, 0.00)
            ]
        )
    ]

    static func makeCollage(templateName: String, images: [UIImage]) -> UIImage? {
        guard
            let config = templateConfigs[templateName],
            let background = UIImage(named: config.backgroundImage)
        else {
            return nil
        }

        let renderer = UIGraphicsImageRenderer(size: background.size)
        return renderer.image { _ in
            background.draw(in: CGRect(origin: .zero, size: background.size))

            let slots = Array(config.slots.prefix(images.count))
            for (image, slot) in zip(images, slots) {
                let frame = CGRect(
                    x: slot.x * background.size.width,
                    y: slot.y * background.size.height,
                    width: slot.w * background.size.width,
                    height: slot.h * background.size.height
                )

                let context = UIGraphicsGetCurrentContext()
                context?.saveGState()
                context?.translateBy(x: frame.midX, y: frame.midY)
                context?.rotate(by: slot.rotation)

                let rotatedFrame = CGRect(
                    x: -frame.width / 2,
                    y: -frame.height / 2,
                    width: frame.width,
                    height: frame.height
                )

                drawScrapbookPrint(image: image, in: rotatedFrame)
                context?.restoreGState()
            }
        }
    }

    private static func drawScrapbookPrint(image: UIImage, in rect: CGRect) {
        let context = UIGraphicsGetCurrentContext()
        context?.saveGState()
        context?.setShadow(offset: CGSize(width: 0, height: 8), blur: 14, color: UIColor.black.withAlphaComponent(0.20).cgColor)
        let photoPath = UIBezierPath(roundedRect: rect, cornerRadius: 4)
        photoPath.addClip()
        drawAspectFill(image: image, in: rect)
        context?.restoreGState()
    }

    private static func drawAspectFill(image: UIImage, in rect: CGRect) {
        let imageSize = image.size
        guard imageSize.width > 0, imageSize.height > 0 else { return }

        let widthScale = rect.width / imageSize.width
        let heightScale = rect.height / imageSize.height
        let scale = max(widthScale, heightScale)
        let scaledSize = CGSize(width: imageSize.width * scale, height: imageSize.height * scale)

        let drawRect = CGRect(
            x: rect.midX - scaledSize.width / 2,
            y: rect.midY - scaledSize.height / 2,
            width: scaledSize.width,
            height: scaledSize.height
        )

        image.draw(in: drawRect)
    }
}

final class ScrapbookViewController: UIViewController {

    private var hasStartedCaptureFlow = false
    private var momentTitle = ""
    private var momentTag = ""
    private var momentDescription = ""
    private var selectedImage: UIImage?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Capture Moment"
        view.backgroundColor = .clear
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        guard !hasStartedCaptureFlow else {
            if navigationController?.topViewController == self {
                closeCaptureFlow(animated: false)
            }
            return
        }
        hasStartedCaptureFlow = true
        presentDetailsSheet()
    }

    private func presentDetailsSheet() {
        let detailsVC = CaptureMomentDetailsViewController(
            initialTitle: momentTitle,
            initialTag: momentTag,
            initialDescription: momentDescription
        )

        detailsVC.onCancel = { [weak self] in
            self?.closeCaptureFlow()
        }

        detailsVC.onPickCamera = { [weak detailsVC] in
            detailsVC?.requestCameraPermission()
        }

        detailsVC.onPickPhotos = { [weak detailsVC] in
            detailsVC?.requestPhotoLibraryPermission()
        }

        detailsVC.onImagePicked = { [weak self, weak detailsVC] image in
            guard let self, let detailsVC else { return }
            self.momentTitle = detailsVC.currentTitleText
            self.momentTag = detailsVC.currentTagText
            self.momentDescription = detailsVC.currentDescriptionText
            self.presentPreview(for: image)
        }

        detailsVC.onDone = { [weak self] title, tag, description in
            guard let self else { return }
            self.momentTitle = title.nonEmpty ?? "Untitled Moment"
            self.momentTag = tag
            self.momentDescription = description

            if let selectedImage = self.selectedImage {
                self.presentPreview(for: selectedImage)
            } else {
                self.closeCaptureFlow()
            }
        }

        let nav = UINavigationController(rootViewController: detailsVC)
        nav.modalPresentationStyle = .pageSheet
        if let sheet = nav.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = false
            sheet.preferredCornerRadius = 28
        }

        present(nav, animated: true)
    }

    private func closeCaptureFlow(animated: Bool = true) {
        if let nav = navigationController, nav.presentingViewController != nil {
            nav.dismiss(animated: animated)
        } else if presentingViewController != nil {
            dismiss(animated: animated)
        } else {
            navigationController?.popViewController(animated: animated)
        }
    }

    private func showCameraUnavailableAlert() {
        let alert = UIAlertController(
            title: "Camera Unavailable",
            message: "This device or simulator does not support the camera.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    private func presentPreview(for image: UIImage) {
        selectedImage = image
        navigationController?.setNavigationBarHidden(false, animated: true)

        let showPreview = { [weak self] in
            guard let self else { return }
            let previewVC = MemoryPreviewViewController(
                image: image,
                titleText: momentTitle,
                tagText: momentTag,
                descriptionText: momentDescription,
                date: Date(),
                shareAction: { [weak self] preview in
                    self?.finalizeSave(saveToMemories: true, saveToPhotos: false, presenter: preview)
                }
            )

            self.navigationController?.pushViewController(previewVC, animated: true)
        }

        showPreview()
    }

    private func presentSaveOptions(from preview: UIViewController) {
        let alert = UIAlertController(
            title: "Save Memory",
            message: "Choose where this moment should be saved.",
            preferredStyle: .actionSheet
        )

        alert.addAction(UIAlertAction(title: "Save to Memories", style: .default) { [weak self] _ in
            self?.finalizeSave(saveToMemories: true, saveToPhotos: false, presenter: preview)
        })
        alert.addAction(UIAlertAction(title: "Save to Photos", style: .default) { [weak self] _ in
            self?.finalizeSave(saveToMemories: false, saveToPhotos: true, presenter: preview)
        })
        alert.addAction(UIAlertAction(title: "Save to Both", style: .default) { [weak self] _ in
            self?.finalizeSave(saveToMemories: true, saveToPhotos: true, presenter: preview)
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        preview.present(alert, animated: true)
    }

    private func finalizeSave(saveToMemories: Bool, saveToPhotos: Bool, presenter: UIViewController) {
        guard let image = selectedImage, let imageData = image.jpegData(compressionQuality: 0.85) else { return }

        if saveToMemories {
            let memory = MemoryModel(
                id: UUID(),
                title: momentTitle,
                tag: momentTag,
                details: momentDescription,
                date: Date(),
                imageData: imageData,
                source: .collaborativeCapture
            )
            MemoriesManager.shared.save(memory: memory)
        }

        if saveToPhotos {
            UIImageWriteToSavedPhotosAlbum(image, self, #selector(imageSaved(_:didFinishSavingWithError:contextInfo:)), nil)
        }

        let successAlert = UIAlertController(
            title: "Memory Saved",
            message: "Your moment was saved successfully.",
            preferredStyle: .alert
        )
        successAlert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            self?.closeCaptureFlow()
        })

        presenter.present(successAlert, animated: true)
    }

    @objc private func imageSaved(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if let error {
            print("Gallery save error: \(error.localizedDescription)")
        }
    }
}

final class CaptureMomentDetailsViewController: UIViewController {

    var onDone: ((String, String, String) -> Void)?
    var onCancel: (() -> Void)?
    var onPickCamera: (() -> Void)?
    var onPickPhotos: (() -> Void)?
    var onImagePicked: ((UIImage) -> Void)?

    private let initialTitle: String
    private let initialTag: String
    private let initialDescription: String
    private var didAction = false

    private let stackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()

    private let titleField = CaptureTextField(placeholder: "Title")
    private let tagField = CaptureTextField(placeholder: "Tag")
    private let descriptionView: UITextView = {
        let view = UITextView()
        view.font = UIFont.systemFont(ofSize: 17)
        view.backgroundColor = AppTheme.cardBackground
        view.textColor = .label
        view.tintColor = AppTheme.darkGreen
        view.layer.cornerRadius = 18
        view.textContainerInset = UIEdgeInsets(top: 14, left: 12, bottom: 14, right: 12)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let descriptionPlaceholderLabel: UILabel = {
        let label = UILabel()
        label.text = "Description"
        label.font = UIFont.systemFont(ofSize: 17)
        label.textColor = AppTheme.mutedText.withAlphaComponent(0.55)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let mediaToolbar = CaptureMediaToolbarView()

    init(initialTitle: String, initialTag: String, initialDescription: String) {
        self.initialTitle = initialTitle
        self.initialTag = initialTag
        self.initialDescription = initialDescription
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppTheme.background
        title = "Activity Moment"
        navigationController?.navigationBar.tintColor = AppTheme.darkGreen
        navigationController?.navigationBar.titleTextAttributes = [
            .foregroundColor: AppTheme.darkGreen,
            .font: UIFont.systemFont(ofSize: 18, weight: .bold)
        ]
        setupUI()
        mediaToolbar.onCameraTapped = { [weak self] in
            self?.handleCameraTapped()
        }
        mediaToolbar.onPhotosTapped = { [weak self] in
            self?.handlePhotosTapped()
        }
        setupMediaToolbar()
        configure()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if (navigationController?.isBeingDismissed == true || isBeingDismissed) && !didAction {
            onCancel?()
        }
    }

    private func setupUI() {
        let descriptionLabel = UILabel()
        descriptionLabel.text = "Add a title, tag, and description for this memory."
        descriptionLabel.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        descriptionLabel.textColor = AppTheme.mutedText
        descriptionLabel.numberOfLines = 0
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(descriptionLabel)
        view.addSubview(stackView)

        stackView.addArrangedSubview(titleField)
        stackView.addArrangedSubview(tagField)
        stackView.addArrangedSubview(descriptionView)
        descriptionView.addSubview(descriptionPlaceholderLabel)
        descriptionView.delegate = self

        NSLayoutConstraint.activate([
            descriptionLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            descriptionLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            descriptionLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            stackView.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 18),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            titleField.heightAnchor.constraint(equalToConstant: 52),
            tagField.heightAnchor.constraint(equalToConstant: 52),
            descriptionView.heightAnchor.constraint(equalToConstant: 120)
        ])

        NSLayoutConstraint.activate([
            descriptionPlaceholderLabel.topAnchor.constraint(equalTo: descriptionView.topAnchor, constant: 14),
            descriptionPlaceholderLabel.leadingAnchor.constraint(equalTo: descriptionView.leadingAnchor, constant: 17)
        ])
    }

    private func setupMediaToolbar() {
        view.addSubview(mediaToolbar)

        NSLayoutConstraint.activate([
            mediaToolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            mediaToolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            mediaToolbar.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor, constant: -16)
        ])
    }

    private func configure() {
        titleField.text = initialTitle
        tagField.text = initialTag
        descriptionView.text = initialDescription
        descriptionPlaceholderLabel.isHidden = !initialDescription.isEmpty
    }

    var currentTitleText: String {
        titleField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    var currentTagText: String {
        tagField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    var currentDescriptionText: String {
        descriptionView.text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func handleCameraTapped() {
        view.endEditing(true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            self?.onPickCamera?()
        }
    }

    private func handlePhotosTapped() {
        view.endEditing(true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            self?.onPickPhotos?()
        }
    }

    func requestCameraPermission() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            openCamera()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    granted ? self?.openCamera() : self?.showPermissionDeniedAlert(for: "Camera")
                }
            }
        default:
            showPermissionDeniedAlert(for: "Camera")
        }
    }

    func requestPhotoLibraryPermission() {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        switch status {
        case .authorized, .limited:
            openPhotoLibrary()
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { [weak self] status in
                DispatchQueue.main.async {
                    if status == .authorized || status == .limited {
                        self?.openPhotoLibrary()
                    } else {
                        self?.showPermissionDeniedAlert(for: "Photo Library")
                    }
                }
            }
        default:
            showPermissionDeniedAlert(for: "Photo Library")
        }
    }

    private func openCamera() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            showCameraUnavailableAlert()
            return
        }

        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = self
        present(picker, animated: true)
    }

    private func openPhotoLibrary() {
        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.selectionLimit = 1
        configuration.filter = .images

        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }

    private func showPermissionDeniedAlert(for source: String) {
        let alert = UIAlertController(
            title: "\(source) Access Denied",
            message: "Please enable \(source) access in Settings to continue.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Open Settings", style: .default) { _ in
            UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!)
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    private func showCameraUnavailableAlert() {
        let alert = UIAlertController(
            title: "Camera Unavailable",
            message: "This device or simulator does not support the camera.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    @objc private func cancelTapped() {
        dismiss(animated: true) { [weak self] in
            self?.onCancel?()
        }
    }

    @objc private func doneTapped() {
        let title = titleField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let tag = tagField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let description = descriptionView.text.trimmingCharacters(in: .whitespacesAndNewlines)

        dismiss(animated: true) { [weak self] in
            self?.onDone?(title, tag, description)
        }
    }
}

extension CaptureMomentDetailsViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        descriptionPlaceholderLabel.isHidden = !textView.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

extension CaptureMomentDetailsViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        guard let provider = results.first?.itemProvider else {
            dismiss(animated: true)
            return
        }

        dismiss(animated: true) { [weak self] in
            provider.loadObject(ofClass: UIImage.self) { image, _ in
                DispatchQueue.main.async {
                    guard let image = image as? UIImage else { return }
                    self?.didAction = true
                    self?.dismiss(animated: true) {
                        self?.onImagePicked?(image)
                    }
                }
            }
        }
    }
}

extension CaptureMomentDetailsViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        guard let image = info[.originalImage] as? UIImage else {
            dismiss(animated: true)
            return
        }

        dismiss(animated: true) { [weak self] in
            self?.didAction = true
            self?.dismiss(animated: true) {
                self?.onImagePicked?(image)
            }
        }
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        dismiss(animated: true)
    }
}

final class CaptureMediaToolbarView: UIView {

    var onPhotosTapped: (() -> Void)?
    var onCameraTapped: (() -> Void)?

    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = AppTheme.cardBackground
        view.layer.cornerRadius = 16
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.10
        view.layer.shadowRadius = 12
        view.layer.shadowOffset = CGSize(width: 0, height: 6)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let stackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.distribution = .equalSpacing
        stackView.spacing = 18
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()

    private let photosButton = CaptureIconButton(systemName: "photo.on.rectangle")
    private let cameraButton = CaptureIconButton(systemName: "camera")

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        translatesAutoresizingMaskIntoConstraints = false
        heightAnchor.constraint(equalToConstant: 68).isActive = true

        addSubview(containerView)
        containerView.addSubview(stackView)
        stackView.addArrangedSubview(photosButton)
        stackView.addArrangedSubview(cameraButton)

        photosButton.addTarget(self, action: #selector(photosTapped), for: .touchUpInside)
        cameraButton.addTarget(self, action: #selector(cameraTapped), for: .touchUpInside)

        NSLayoutConstraint.activate([
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            containerView.topAnchor.constraint(equalTo: topAnchor),
            containerView.bottomAnchor.constraint(equalTo: bottomAnchor),

            stackView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: 68)
    }

    @objc private func photosTapped() {
        onPhotosTapped?()
    }

    @objc private func cameraTapped() {
        onCameraTapped?()
    }
}

final class CaptureIconButton: UIButton {
    init(systemName: String) {
        super.init(frame: .zero)
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
        let image = UIImage(systemName: systemName, withConfiguration: config)
        setImage(image, for: .normal)
        tintColor = AppTheme.darkGreen
        backgroundColor = AppTheme.softGreenBackground
        layer.cornerRadius = 14
        clipsToBounds = true
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: 46),
            heightAnchor.constraint(equalToConstant: 46)
        ])
        accessibilityLabel = systemName.contains("camera") ? "Open camera" : "Open photos"
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class CaptureTextField: UITextField {
    init(placeholder: String) {
        super.init(frame: .zero)
        self.placeholder = placeholder
        backgroundColor = AppTheme.cardBackground
        layer.cornerRadius = 18
        font = UIFont.systemFont(ofSize: 17)
        textColor = .label
        tintColor = AppTheme.darkGreen
        borderStyle = .none
        clearButtonMode = .whileEditing
        autocapitalizationType = .words
        setLeftPadding(14)
        translatesAutoresizingMaskIntoConstraints = false
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setLeftPadding(_ value: CGFloat) {
        let spacer = UIView(frame: CGRect(x: 0, y: 0, width: value, height: 1))
        leftView = spacer
        leftViewMode = .always
    }
}

private extension String {
    var nonEmpty: String? {
        isEmpty ? nil : self
    }
}
