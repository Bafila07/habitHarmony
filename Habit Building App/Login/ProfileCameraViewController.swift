import UIKit
import AVFoundation
import Photos
import PhotosUI

protocol ProfileCameraViewControllerDelegate: AnyObject {
    func cameraViewController(_ picker: ProfileCameraViewController, didSelectImage image: UIImage)
}

class ProfileCameraViewController: UIViewController {

    weak var delegate: ProfileCameraViewControllerDelegate?
    
    // MARK: - Capture Elements
    private var captureSession: AVCaptureSession?
    private var backCamera: AVCaptureDevice?
    private var frontCamera: AVCaptureDevice?
    private var currentCamera: AVCaptureDevice?
    private var photoOutput: AVCapturePhotoOutput?
    private var previewLayer: AVCaptureVideoPreviewLayer?
    
    private var isUsingFrontCamera = false
    private var isFlashOn = false
    
    // MARK: - UI Controls
    private let cameraPreviewView: UIView = {
        let view = UIView()
        view.backgroundColor = .black
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let closeButton: UIButton = {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .regular)
        button.setImage(UIImage(systemName: "xmark", withConfiguration: config), for: .normal)
        button.tintColor = .white
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let flashButton: UIButton = {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .regular)
        button.setImage(UIImage(systemName: "bolt.slash.fill", withConfiguration: config), for: .normal)
        button.tintColor = .white
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let shutterOuterRing: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.layer.borderColor = UIColor.white.cgColor
        view.layer.borderWidth = 4
        view.layer.cornerRadius = 36
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let shutterButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = .white
        button.layer.cornerRadius = 28
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let galleryButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        button.layer.cornerRadius = 8
        button.clipsToBounds = true
        button.contentMode = .scaleAspectFill
        button.translatesAutoresizingMaskIntoConstraints = false
        
        // Default gallery icon in case there is no media yet
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
        button.setImage(UIImage(systemName: "photo.on.rectangle", withConfiguration: config), for: .normal)
        button.tintColor = .white
        return button
    }()
    
    private let flipButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        button.layer.cornerRadius = 20
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
        button.setImage(UIImage(systemName: "arrow.triangle.2.circlepath", withConfiguration: config), for: .normal)
        button.tintColor = .white
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    // Fallback UI when running on simulator (where there's no camera hardware)
    private let simulatorLabel: UILabel = {
        let label = UILabel()
        label.text = "Camera is not available on simulator\nTap Gallery to select a photo"
        label.textColor = .lightGray
        label.numberOfLines = 0
        label.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        label.isHidden = true
        return label
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        checkPermissionsAndStartCamera()
        fetchLatestPhotoForGalleryButton()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = cameraPreviewView.bounds
    }
    
    override var prefersStatusBarHidden: Bool {
        return true
    }

    // MARK: - Layout & Setup
    private func setupUI() {
        view.backgroundColor = .black
        
        view.addSubview(cameraPreviewView)
        view.addSubview(simulatorLabel)
        view.addSubview(closeButton)
        view.addSubview(flashButton)
        view.addSubview(shutterOuterRing)
        view.addSubview(shutterButton)
        view.addSubview(galleryButton)
        view.addSubview(flipButton)
        
        NSLayoutConstraint.activate([
            cameraPreviewView.topAnchor.constraint(equalTo: view.topAnchor),
            cameraPreviewView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            cameraPreviewView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            cameraPreviewView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            simulatorLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            simulatorLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            simulatorLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            simulatorLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
            
            closeButton.topAnchor.constraint(equalTo: view.topAnchor, constant: 24),
            closeButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            closeButton.widthAnchor.constraint(equalToConstant: 44),
            closeButton.heightAnchor.constraint(equalToConstant: 44),
            
            flashButton.topAnchor.constraint(equalTo: view.topAnchor, constant: 24),
            flashButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            flashButton.widthAnchor.constraint(equalToConstant: 44),
            flashButton.heightAnchor.constraint(equalToConstant: 44),
            
            shutterOuterRing.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            shutterOuterRing.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -40),
            shutterOuterRing.widthAnchor.constraint(equalToConstant: 72),
            shutterOuterRing.heightAnchor.constraint(equalToConstant: 72),
            
            shutterButton.centerXAnchor.constraint(equalTo: shutterOuterRing.centerXAnchor),
            shutterButton.centerYAnchor.constraint(equalTo: shutterOuterRing.centerYAnchor),
            shutterButton.widthAnchor.constraint(equalToConstant: 56),
            shutterButton.heightAnchor.constraint(equalToConstant: 56),
            
            galleryButton.centerYAnchor.constraint(equalTo: shutterOuterRing.centerYAnchor),
            galleryButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            galleryButton.widthAnchor.constraint(equalToConstant: 48),
            galleryButton.heightAnchor.constraint(equalToConstant: 48),
            
            flipButton.centerYAnchor.constraint(equalTo: shutterOuterRing.centerYAnchor),
            flipButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            flipButton.widthAnchor.constraint(equalToConstant: 40),
            flipButton.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        flashButton.addTarget(self, action: #selector(flashTapped), for: .touchUpInside)
        shutterButton.addTarget(self, action: #selector(shutterTapped), for: .touchUpInside)
        galleryButton.addTarget(self, action: #selector(galleryTapped), for: .touchUpInside)
        flipButton.addTarget(self, action: #selector(flipTapped), for: .touchUpInside)
    }

    // MARK: - Camera & Permissions Flow
    private func checkPermissionsAndStartCamera() {
        let cameraStatus = AVCaptureDevice.authorizationStatus(for: .video)
        switch cameraStatus {
        case .authorized:
            self.setupCamera()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    if granted {
                        self?.setupCamera()
                    } else {
                        self?.showSimulatorFallback(message: "Camera access denied.\nPlease enable camera permission in Settings.")
                    }
                }
            }
        case .restricted, .denied:
            showSimulatorFallback(message: "Camera access denied.\nPlease enable camera permission in Settings.")
        @unknown default:
            break
        }
    }
    
    private func setupCamera() {
        #if targetEnvironment(simulator)
        showSimulatorFallback(message: "Camera is not available on simulator\nTap Gallery to select a photo")
        #else
        let session = AVCaptureSession()
        session.sessionPreset = .photo
        self.captureSession = session
        
        // Find front/back devices
        let deviceDiscovery = AVCaptureDevice.DiscoverySession(
            deviceTypes: [.builtInWideAngleCamera],
            mediaType: .video,
            position: .unspecified
        )
        
        for device in deviceDiscovery.devices {
            if device.position == .back {
                backCamera = device
            } else if device.position == .front {
                frontCamera = device
            }
        }
        
        currentCamera = backCamera ?? frontCamera
        guard let camera = currentCamera else {
            showSimulatorFallback(message: "No camera devices found.")
            return
        }
        
        do {
            let input = try AVCaptureDeviceInput(device: camera)
            if session.canAddInput(input) {
                session.addInput(input)
            }
            
            let output = AVCapturePhotoOutput()
            if session.canAddOutput(output) {
                session.addOutput(output)
                self.photoOutput = output
            }
            
            let preview = AVCaptureVideoPreviewLayer(session: session)
            preview.videoGravity = .resizeAspectFill
            preview.frame = cameraPreviewView.bounds
            cameraPreviewView.layer.addSublayer(preview)
            self.previewLayer = preview
            
            // Start running asynchronously
            DispatchQueue.global(qos: .userInitiated).async {
                session.startRunning()
            }
        } catch {
            showSimulatorFallback(message: "Failed to initialize camera input:\n\(error.localizedDescription)")
        }
        #endif
    }
    
    private func showSimulatorFallback(message: String) {
        simulatorLabel.text = message
        simulatorLabel.isHidden = false
        flashButton.isHidden = true
        flipButton.isHidden = true
    }

    // MARK: - Actions
    @objc private func closeTapped() {
        dismiss(animated: true)
    }
    
    @objc private func flashTapped() {
        guard let camera = currentCamera, camera.hasFlash else { return }
        
        do {
            try camera.lockForConfiguration()
            if isFlashOn {
                flashButton.setImage(UIImage(systemName: "bolt.slash.fill"), for: .normal)
                isFlashOn = false
            } else {
                flashButton.setImage(UIImage(systemName: "bolt.fill"), for: .normal)
                isFlashOn = true
            }
            camera.unlockForConfiguration()
        } catch {
            print("Failed to toggle flash: \(error)")
        }
    }
    
    @objc private func shutterTapped() {
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
        
        #if targetEnvironment(simulator)
        // In simulator, generate a beautiful dummy avatar photo dynamically
        let colors: [UIColor] = [.systemTeal, .systemIndigo, .systemPink, .systemOrange, .systemPurple]
        let randomColor = colors.randomElement() ?? .systemBlue
        let mockImage = createMockAvatarImage(color: randomColor)
        
        delegate?.cameraViewController(self, didSelectImage: mockImage)
        dismiss(animated: true)
        #else
        guard let output = photoOutput else { return }
        let settings = AVCapturePhotoSettings()
        
        if let camera = currentCamera, camera.hasFlash {
            settings.flashMode = isFlashOn ? .on : .off
        }
        
        output.capturePhoto(with: settings, delegate: self)
        #endif
    }
    
    @objc private func flipTapped() {
        guard let session = captureSession else { return }
        
        session.beginConfiguration()
        
        // Remove existing input
        if let currentInput = session.inputs.first {
            session.removeInput(currentInput)
        }
        
        // Toggle camera
        isUsingFrontCamera.toggle()
        let newCamera = isUsingFrontCamera ? frontCamera : backCamera
        
        guard let camera = newCamera else {
            session.commitConfiguration()
            return
        }
        
        currentCamera = camera
        
        do {
            let newInput = try AVCaptureDeviceInput(device: camera)
            if session.canAddInput(newInput) {
                session.addInput(newInput)
            }
            session.commitConfiguration()
        } catch {
            print("Failed to flip camera input: \(error)")
            session.commitConfiguration()
        }
    }
    
    @objc private func galleryTapped() {
        let libraryStatus = PHPhotoLibrary.authorizationStatus()
        switch libraryStatus {
        case .authorized, .limited:
            presentPHPicker()
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization { [weak self] status in
                DispatchQueue.main.async {
                    if status == .authorized || status == .limited {
                        self?.presentPHPicker()
                    }
                }
            }
        case .restricted, .denied:
            let alert = UIAlertController(
                title: "Gallery Access Needed",
                message: "Please grant photo library access in Settings to select a profile picture.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "Settings", style: .default) { _ in
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            })
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
            present(alert, animated: true)
        @unknown default:
            break
        }
    }
    
    private func presentPHPicker() {
        var config = PHPickerConfiguration()
        config.filter = .images
        config.selectionLimit = 1
        
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = self
        present(picker, animated: true)
    }

    // MARK: - Gallery Photo Loader Helper
    private func fetchLatestPhotoForGalleryButton() {
        let status = PHPhotoLibrary.authorizationStatus()
        guard status == .authorized || status == .limited else { return }
        
        let fetchOptions = PHFetchOptions()
        fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        fetchOptions.fetchLimit = 1
        
        let fetchResult = PHAsset.fetchAssets(with: .image, options: fetchOptions)
        guard let firstAsset = fetchResult.firstObject else { return }
        
        let manager = PHImageManager.default()
        let scale = traitCollection.displayScale
        let targetSize = CGSize(width: 48 * scale, height: 48 * scale)
        let options = PHImageRequestOptions()
        options.isSynchronous = false
        options.deliveryMode = .highQualityFormat
        
        manager.requestImage(for: firstAsset, targetSize: targetSize, contentMode: .aspectFill, options: options) { [weak self] image, _ in
            guard let self = self, let image = image else { return }
            DispatchQueue.main.async {
                self.galleryButton.setImage(nil, for: .normal)
                self.galleryButton.setBackgroundImage(image, for: .normal)
            }
        }
    }
    
    private func createMockAvatarImage(color: UIColor) -> UIImage {
        let size = CGSize(width: 300, height: 300)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            // Draw colorful circle background
            color.setFill()
            ctx.cgContext.fillEllipse(in: CGRect(origin: .zero, size: size))
            
            // Draw simple custom mock vector face representation (for high-end appeal!)
            UIColor.white.withAlphaComponent(0.2).setFill()
            ctx.cgContext.fillEllipse(in: CGRect(x: 75, y: 50, width: 150, height: 150)) // Head
            ctx.cgContext.fillEllipse(in: CGRect(x: 30, y: 210, width: 240, height: 240)) // Shoulders
        }
    }
}

// MARK: - AVCapturePhotoCaptureDelegate
extension ProfileCameraViewController: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        if let error = error {
            print("Failed to capture photo: \(error)")
            return
        }
        
        guard let data = photo.fileDataRepresentation(), let image = UIImage(data: data) else { return }
        
        // Correct mirror image orientation for front camera
        let correctedImage: UIImage
        if isUsingFrontCamera, let cgImg = image.cgImage {
            correctedImage = UIImage(cgImage: cgImg, scale: image.scale, orientation: .leftMirrored)
        } else {
            correctedImage = image
        }
        
        delegate?.cameraViewController(self, didSelectImage: correctedImage)
        dismiss(animated: true)
    }
}

// MARK: - PHPickerViewControllerDelegate
extension ProfileCameraViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        
        guard let provider = results.first?.itemProvider, provider.canLoadObject(ofClass: UIImage.self) else { return }
        
        provider.loadObject(ofClass: UIImage.self) { [weak self] image, error in
            guard let self = self, let selectedImage = image as? UIImage else { return }
            DispatchQueue.main.async {
                self.delegate?.cameraViewController(self, didSelectImage: selectedImage)
                self.dismiss(animated: true)
            }
        }
    }
}
