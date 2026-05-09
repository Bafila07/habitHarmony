//
//  CircularProgressView.swift
//  Habit Building App
//
//  Created by GEU on 24/04/26.
//

import UIKit

final class CircularProgressView: UIView {

    private let trackLayer = CAShapeLayer()
    private let progressLayer = CAShapeLayer()
    private let percentageLabel = UILabel()

    private var progress: CGFloat = 0
    private var didSetupPath = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayers()
        setupLabel()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupLayers()
        setupLabel()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        configurePathIfNeeded()
    }

    // MARK: - Setup Layers
    private func setupLayers() {

        trackLayer.strokeColor = AppTheme.lightGreen.withAlphaComponent(0.24).cgColor
        trackLayer.fillColor = UIColor.clear.cgColor
        trackLayer.lineWidth = 8
        trackLayer.lineCap = .round

        progressLayer.strokeColor = AppTheme.primaryGreen.cgColor
        progressLayer.fillColor = UIColor.clear.cgColor
        progressLayer.lineWidth = 8
        progressLayer.lineCap = .round
        progressLayer.strokeEnd = 0

        layer.addSublayer(trackLayer)
        layer.addSublayer(progressLayer)
    }

    // MARK: - Label
    private func setupLabel() {
        percentageLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        percentageLabel.textColor = AppTheme.darkGreen
        percentageLabel.textAlignment = .center
        percentageLabel.translatesAutoresizingMaskIntoConstraints = false

        addSubview(percentageLabel)

        NSLayoutConstraint.activate([
            percentageLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            percentageLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    // MARK: - Path Setup
    private func configurePathIfNeeded() {

        guard bounds.width > 0, bounds.height > 0 else { return }

        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = (min(bounds.width, bounds.height) / 2) - (trackLayer.lineWidth / 2)

        let circularPath = UIBezierPath(
            arcCenter: center,
            radius: radius,
            startAngle: -.pi / 2,
            endAngle: 2 * .pi - .pi / 2,
            clockwise: true
        )

        trackLayer.path = circularPath.cgPath
        progressLayer.path = circularPath.cgPath

        didSetupPath = true
    }

    // MARK: - Public API
    func setProgress(_ value: CGFloat, animated: Bool = true) {

        let clampedValue = max(0, min(1, value))
        progress = clampedValue

        percentageLabel.text = "\(Int(clampedValue * 100))%"

        // Remove previous animations (important)
        progressLayer.removeAllAnimations()

        if animated {
            let animation = CABasicAnimation(keyPath: "strokeEnd")
            animation.fromValue = progressLayer.presentation()?.strokeEnd ?? 0
            animation.toValue = clampedValue
            animation.duration = 0.8
            animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

            progressLayer.strokeEnd = clampedValue
            progressLayer.add(animation, forKey: "progressAnim")
        } else {
            progressLayer.strokeEnd = clampedValue
        }
    }

    func setProgressColor(_ color: UIColor) {
        progressLayer.strokeColor = color.cgColor
        percentageLabel.textColor = color
    }
}
