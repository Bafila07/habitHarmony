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
                (0.14, 0.13, 0.50, 0.17, -0.10),
                (0.38, 0.25, 0.46, 0.14, 0.08),
                (0.52, 0.45, 0.24, 0.14, -0.01),
                (0.20, 0.54, 0.44, 0.24, 0.04)
            ]
        ),
        "frame2": TemplateConfig(
            backgroundImage: "frame2",
            slots: [
                (0.13, 0.16, 0.30, 0.25, 0.03),
                (0.58, 0.10, 0.30, 0.26, -0.03),
                (0.13, 0.64, 0.30, 0.26, -0.03),
                (0.55, 0.61, 0.30, 0.25, 0.05)
            ]
        ),
        "frame3": TemplateConfig(
            backgroundImage: "frame3",
            slots: [
                (0.39, 0.18, 0.30, 0.18, 0.03),
                (0.66, 0.39, 0.30, 0.17, -0.04),
                (0.34, 0.58, 0.30, 0.17, -0.03),
                (0.07, 0.79, 0.30, 0.17, 0.05)
            ]
        ),
        "frame4": TemplateConfig(
            backgroundImage: "frame4",
            slots: [
                (0.15, 0.11, 0.36, 0.24, -0.08),
                (0.50, 0.29, 0.36, 0.24, 0.07),
                (0.14, 0.48, 0.36, 0.24, -0.06),
                (0.50, 0.65, 0.36, 0.24, 0.06)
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

                drawAspectFill(image: image, in: rotatedFrame)
                context?.restoreGState()
            }
        }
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

        guard !hasStartedCaptureFlow else { return }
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

        detailsVC.onDone = { [weak self] title, tag, description in
            guard let self else { return }
            self.momentTitle = title.nonEmpty ?? "Untitled Moment"
            self.momentTag = tag
            self.momentDescription = description
            self.presentPhotoSourcePicker()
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

    private func presentPhotoSourcePicker() {
        let alert = UIAlertController(
            title: "Add Photo",
            message: "Choose camera or photos.",
            preferredStyle: .actionSheet
        )

        alert.addAction(UIAlertAction(title: "Open Camera", style: .default) { [weak self] _ in
            self?.requestCameraPermission()
        })
        alert.addAction(UIAlertAction(title: "Open Photos", style: .default) { [weak self] _ in
            self?.requestPhotoLibraryPermission()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { [weak self] _ in
            self?.closeCaptureFlow()
        })

        present(alert, animated: true)
    }

    private func requestCameraPermission() {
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

    private func requestPhotoLibraryPermission() {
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
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else { return }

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
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { [weak self] _ in
            self?.closeCaptureFlow()
        })
        present(alert, animated: true)
    }

    private func presentPreview(for image: UIImage) {
        selectedImage = image
        navigationController?.setNavigationBarHidden(false, animated: true)

        let previewVC = MemoryPreviewViewController(
            image: image,
            titleText: momentTitle,
            tagText: momentTag,
            descriptionText: momentDescription,
            date: Date(),
            shareAction: { [weak self] preview in
                self?.presentSaveOptions(from: preview)
            }
        )

        navigationController?.pushViewController(previewVC, animated: true)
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

extension ScrapbookViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        guard let provider = results.first?.itemProvider else {
            dismiss(animated: true) { [weak self] in
                self?.closeCaptureFlow()
            }
            return
        }

        dismiss(animated: true)

        provider.loadObject(ofClass: UIImage.self) { [weak self] image, _ in
            DispatchQueue.main.async {
                guard let image = image as? UIImage else { return }
                self?.presentPreview(for: image)
            }
        }
    }
}

extension ScrapbookViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        dismiss(animated: true)

        guard let image = info[.originalImage] as? UIImage else { return }
        presentPreview(for: image)
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        dismiss(animated: true) { [weak self] in
            self?.closeCaptureFlow()
        }
    }
}

final class CaptureMomentDetailsViewController: UIViewController {

    var onDone: ((String, String, String) -> Void)?
    var onCancel: (() -> Void)?

    private let initialTitle: String
    private let initialTag: String
    private let initialDescription: String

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
        view.backgroundColor = UIColor.systemGray6
        view.layer.cornerRadius = 18
        view.textContainerInset = UIEdgeInsets(top: 14, left: 12, bottom: 14, right: 12)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let descriptionPlaceholderLabel: UILabel = {
        let label = UILabel()
        label.text = "Description"
        label.font = UIFont.systemFont(ofSize: 17)
        label.textColor = .placeholderText
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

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
        view.backgroundColor = .systemBackground
        title = "Activity Moment"
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "xmark"),
            style: .plain,
            target: self,
            action: #selector(cancelTapped)
        )
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "checkmark"),
            style: .done,
            target: self,
            action: #selector(doneTapped)
        )
        navigationItem.leftBarButtonItem?.tintColor = .black
        navigationItem.rightBarButtonItem?.tintColor = .systemBlue
        setupUI()
        configure()
    }

    private func setupUI() {
        let descriptionLabel = UILabel()
        descriptionLabel.text = "Add a title, tag, and description for this memory."
        descriptionLabel.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        descriptionLabel.textColor = .secondaryLabel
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

    private func configure() {
        titleField.text = initialTitle
        tagField.text = initialTag
        descriptionView.text = initialDescription
        descriptionPlaceholderLabel.isHidden = !initialDescription.isEmpty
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

final class CaptureTextField: UITextField {
    init(placeholder: String) {
        super.init(frame: .zero)
        self.placeholder = placeholder
        backgroundColor = UIColor.systemGray6
        layer.cornerRadius = 18
        font = UIFont.systemFont(ofSize: 17)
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
