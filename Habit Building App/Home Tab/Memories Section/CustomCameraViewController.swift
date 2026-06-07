import UIKit
import AVFoundation
import PhotosUI

class CustomCameraViewController: UIViewController {

    @IBOutlet weak var previewView: UIView!
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var flashButton: UIButton!
    @IBOutlet weak var shutterButton: UIButton!
    @IBOutlet weak var galleryButton: UIButton!
    @IBOutlet weak var flipButton: UIButton!

    private var captureSession: AVCaptureSession?
    private var photoOutput: AVCapturePhotoOutput?
    private var videoPreviewLayer: AVCaptureVideoPreviewLayer?

    private var currentCameraPosition: AVCaptureDevice.Position = .back
    private var isFlashOn = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        checkPermissions()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if let connection = videoPreviewLayer?.connection,
           connection.isVideoRotationAngleSupported(90) {
            connection.videoRotationAngle = 90
        }
        videoPreviewLayer?.frame = previewView.bounds
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let session = captureSession, !session.isRunning {
            DispatchQueue.global(qos: .background).async {
                session.startRunning()
            }
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if let session = captureSession, session.isRunning {
            DispatchQueue.global(qos: .background).async {
                session.stopRunning()
            }
        }
    }

    private func setupUI() {
        // Shutter Button
        shutterButton.layer.cornerRadius = 40
        shutterButton.layer.borderWidth = 5
        shutterButton.layer.borderColor = UIColor.white.cgColor
        shutterButton.backgroundColor = .clear

        let innerCircle = UIView(frame: CGRect(x: 5, y: 5, width: 70, height: 70))
        innerCircle.layer.cornerRadius = 35
        innerCircle.backgroundColor = .white
        innerCircle.isUserInteractionEnabled = false
        shutterButton.addSubview(innerCircle)

        // Close button
        let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .regular)
        closeButton.setImage(UIImage(systemName: "xmark", withConfiguration: config), for: .normal)
        
        // Flash button
        updateFlashButtonUI()

        // Flip button
        flipButton.setImage(UIImage(systemName: "arrow.trianglehead.2.clockwise.rotate.90.camera.fill", withConfiguration: config), for: .normal)

        // Gallery button - fetch latest photo thumbnail if possible
        galleryButton.layer.cornerRadius = 8
        galleryButton.clipsToBounds = true
        galleryButton.backgroundColor = .darkGray
        fetchLatestPhoto()
    }

    private func checkPermissions() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            setupCamera()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                if granted {
                    DispatchQueue.main.async {
                        self?.setupCamera()
                    }
                } else {
                    DispatchQueue.main.async {
                        self?.disableCameraControls()
                    }
                }
            }
        default:
            showPermissionAlert()
            disableCameraControls()
        }
    }

    private func disableCameraControls() {
        shutterButton.isEnabled = false
        flipButton.isEnabled = false
        flashButton.isEnabled = false
        shutterButton.alpha = 0.5
        flipButton.alpha = 0.5
        flashButton.alpha = 0.5
    }

    private func setupCamera() {
        let session = AVCaptureSession()
        session.sessionPreset = .photo
        self.captureSession = session

        guard let videoCaptureDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: currentCameraPosition) else { return }

        let videoInput: AVCaptureDeviceInput
        do {
            videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
        } catch {
            return
        }

        if session.canAddInput(videoInput) {
            session.addInput(videoInput)
        } else {
            return
        }

        let output = AVCapturePhotoOutput()
        if session.canAddOutput(output) {
            session.addOutput(output)
            self.photoOutput = output
        } else {
            return
        }

        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.videoGravity = .resizeAspectFill
        previewLayer.frame = previewView.bounds
        previewView.layer.addSublayer(previewLayer)
        self.videoPreviewLayer = previewLayer

        DispatchQueue.global(qos: .background).async {
            session.startRunning()
        }
    }

    private func updateFlashButtonUI() {
        let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .regular)
        let iconName = isFlashOn ? "bolt.fill" : "bolt.slash.fill"
        flashButton.setImage(UIImage(systemName: iconName, withConfiguration: config), for: .normal)
    }

    private func fetchLatestPhoto() {
        let fetchOptions = PHFetchOptions()
        fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        fetchOptions.fetchLimit = 1

        let fetchResult = PHAsset.fetchAssets(with: .image, options: fetchOptions)
        if let asset = fetchResult.firstObject {
            let manager = PHImageManager.default()
            manager.requestImage(for: asset, targetSize: CGSize(width: 88, height: 88), contentMode: .aspectFill, options: nil) { [weak self] image, _ in
                if let image = image {
                    DispatchQueue.main.async {
                        self?.galleryButton.setImage(image.withRenderingMode(.alwaysOriginal), for: .normal)
                    }
                } else {
                    DispatchQueue.main.async {
                        self?.setDefaultGalleryIcon()
                    }
                }
            }
        } else {
            setDefaultGalleryIcon()
        }
    }

    private func setDefaultGalleryIcon() {
        let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .regular)
        galleryButton.setImage(UIImage(systemName: "photo", withConfiguration: config), for: .normal)
        galleryButton.tintColor = .white
    }

    @IBAction func closeTapped(_ sender: UIButton) {
        dismiss(animated: true)
    }

    @IBAction func flashTapped(_ sender: UIButton) {
        isFlashOn.toggle()
        updateFlashButtonUI()
    }

    @IBAction func flipTapped(_ sender: UIButton) {
        guard let session = captureSession,
              let currentInput = session.inputs.first as? AVCaptureDeviceInput else { return }
        
        session.beginConfiguration()
        session.removeInput(currentInput)
        
        currentCameraPosition = currentCameraPosition == .back ? .front : .back
        
        guard let newDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: currentCameraPosition) else {
            session.addInput(currentInput)
            session.commitConfiguration()
            return
        }
        
        do {
            let newInput = try AVCaptureDeviceInput(device: newDevice)
            if session.canAddInput(newInput) {
                session.addInput(newInput)
            } else {
                session.addInput(currentInput)
            }
        } catch {
            session.addInput(currentInput)
        }
        
        session.commitConfiguration()
    }

    @IBAction func shutterTapped(_ sender: UIButton) {
        guard let output = photoOutput else { return }
        let settings = AVCapturePhotoSettings()
        if output.supportedFlashModes.contains(isFlashOn ? .on : .off) {
            settings.flashMode = isFlashOn ? .on : .off
        }
        output.capturePhoto(with: settings, delegate: self)
        
        // Haptic feedback & animation
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        UIView.animate(withDuration: 0.1, animations: {
            self.previewView.alpha = 0
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.previewView.alpha = 1
            }
        }
    }

    @IBAction func galleryTapped(_ sender: UIButton) {
        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.selectionLimit = 1
        configuration.filter = .images

        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }

    private func showPermissionAlert() {
        let alert = UIAlertController(title: "Camera Access Needed", message: "Please enable camera access in Settings to take photos.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Settings", style: .default) { _ in
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
        })
        present(alert, animated: true)
    }

    private func proceedToDetails(with image: UIImage) {
        let previewVC = SaveMemoryPreviewViewController(image: image)
        previewVC.modalPresentationStyle = .fullScreen
        
        previewVC.onSaveSuccess = { [weak self] in
            // Dismiss the entire camera presentation stack to return to Home screen
            self?.presentingViewController?.dismiss(animated: true)
        }
        
        present(previewVC, animated: true)
    }
}

extension CustomCameraViewController: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let data = photo.fileDataRepresentation(), let image = UIImage(data: data) else { return }
        
        // If front camera, mirror the image horizontally so it doesn't look flipped
        var finalImage = image
        if currentCameraPosition == .front, let cgImage = image.cgImage {
            finalImage = UIImage(cgImage: cgImage, scale: image.scale, orientation: .leftMirrored)
        }
        
        proceedToDetails(with: finalImage)
    }
}

extension CustomCameraViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        
        guard let provider = results.first?.itemProvider, provider.canLoadObject(ofClass: UIImage.self) else { return }
        
        provider.loadObject(ofClass: UIImage.self) { [weak self] image, _ in
            if let image = image as? UIImage {
                DispatchQueue.main.async {
                    self?.proceedToDetails(with: image)
                }
            }
        }
    }
}
