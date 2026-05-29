import UIKit

final class TraitChartView: UIView {

    @IBOutlet private var centerTitleLabel: UILabel?
    @IBOutlet private var centerSubtitleLabel: UILabel?
    @IBOutlet private var trendLabel: UILabel?

    @IBOutlet private var foundationTitleLabel: UILabel?
    @IBOutlet private var foundationPercentLabel: UILabel?
    @IBOutlet private var growthTitleLabel: UILabel?
    @IBOutlet private var growthPercentLabel: UILabel?
    @IBOutlet private var responsibilityTitleLabel: UILabel?
    @IBOutlet private var responsibilityPercentLabel: UILabel?
    @IBOutlet private var academicsTitleLabel: UILabel?
    @IBOutlet private var academicsPercentLabel: UILabel?

    private var summaries: [CategoryProgressSummary] = []
    private var chartLayers: [CAShapeLayer] = []
    private var didSetupUI = false

    private let lineWidth: CGFloat = 30
    private let gapAngle: CGFloat = 0.42

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUIIfNeeded()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        setupUIIfNeeded()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        drawSegments()
    }

    func configure(with summaries: [CategoryProgressSummary]) {
        setupUIIfNeeded()
        self.summaries = Array(summaries.prefix(4))

        let tracked = summaries.filter { $0.trackedDays > 0 }
        let avg = tracked.isEmpty ? 0 : tracked.map(\.percent).reduce(0, +) / Double(tracked.count)
        centerTitleLabel?.text = "\(Int(avg.rounded()))%"
        centerTitleLabel?.textColor = AppTheme.progressColor(for: avg)
        trendLabel?.text = tracked.isEmpty
            ? "Add and complete habits to fill this"
            : "Based on completed habit days"

        updateTraitLabels()
        setNeedsLayout()
    }

    private func setupUIIfNeeded() {
        guard !didSetupUI else { return }
        didSetupUI = true

        ensureLabels()
        styleLabels()
        installConstraints()
    }

    private func ensureLabels() {
        centerTitleLabel = centerTitleLabel ?? makeLabel()
        centerSubtitleLabel = centerSubtitleLabel ?? makeLabel()
        trendLabel = trendLabel ?? makeLabel()

        foundationTitleLabel = foundationTitleLabel ?? makeLabel()
        foundationPercentLabel = foundationPercentLabel ?? makeLabel()
        growthTitleLabel = growthTitleLabel ?? makeLabel()
        growthPercentLabel = growthPercentLabel ?? makeLabel()
        responsibilityTitleLabel = responsibilityTitleLabel ?? makeLabel()
        responsibilityPercentLabel = responsibilityPercentLabel ?? makeLabel()
        academicsTitleLabel = academicsTitleLabel ?? makeLabel()
        academicsPercentLabel = academicsPercentLabel ?? makeLabel()
    }

    private func makeLabel() -> UILabel {
        let label = UILabel()
        addSubview(label)
        return label
    }

    private func styleLabels() {
        guard
            let centerTitleLabel,
            let centerSubtitleLabel,
            let trendLabel
        else { return }

        backgroundColor = .clear

        centerTitleLabel.font = UIFont.systemFont(ofSize: 32, weight: .heavy)
        centerTitleLabel.textAlignment = .center
        centerTitleLabel.textColor = AppTheme.darkGreen

        centerSubtitleLabel.text = "Overall Progress"
        centerSubtitleLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        centerSubtitleLabel.textColor = AppTheme.darkGreen
        centerSubtitleLabel.textAlignment = .center

        trendLabel.text = "Based on completed habit days"
        trendLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        trendLabel.textColor = AppTheme.darkGreen
        trendLabel.textAlignment = .center
        trendLabel.backgroundColor = AppTheme.softGreenBackground
        trendLabel.layer.cornerRadius = 16
        trendLabel.layer.masksToBounds = true

        titleLabels.forEach {
            $0.font = UIFont.systemFont(ofSize: 15, weight: .heavy)
            $0.adjustsFontSizeToFitWidth = true
            $0.minimumScaleFactor = 0.72
            $0.numberOfLines = 1
        }

        percentLabels.forEach {
            $0.font = UIFont.monospacedDigitSystemFont(ofSize: 22, weight: .heavy)
            $0.textColor = AppTheme.darkGreen
            $0.adjustsFontSizeToFitWidth = true
            $0.minimumScaleFactor = 0.72
        }

        [
            foundationTitleLabel,
            foundationPercentLabel,
            growthTitleLabel,
            growthPercentLabel,
            responsibilityTitleLabel,
            responsibilityPercentLabel,
            academicsTitleLabel,
            academicsPercentLabel,
            centerTitleLabel,
            centerSubtitleLabel,
            trendLabel
        ].compactMap { $0 }.forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        foundationTitleLabel?.textAlignment = .left
        foundationPercentLabel?.textAlignment = .left
        academicsTitleLabel?.textAlignment = .left
        academicsPercentLabel?.textAlignment = .left
        growthTitleLabel?.textAlignment = .right
        growthPercentLabel?.textAlignment = .right
        responsibilityTitleLabel?.textAlignment = .right
        responsibilityPercentLabel?.textAlignment = .right
    }

    private func installConstraints() {
        guard
            let centerTitleLabel,
            let centerSubtitleLabel,
            let trendLabel,
            let foundationTitleLabel,
            let foundationPercentLabel,
            let growthTitleLabel,
            let growthPercentLabel,
            let responsibilityTitleLabel,
            let responsibilityPercentLabel,
            let academicsTitleLabel,
            let academicsPercentLabel
        else { return }

        NSLayoutConstraint.activate([
            trendLabel.topAnchor.constraint(equalTo: topAnchor, constant: 22),
            trendLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            trendLabel.heightAnchor.constraint(equalToConstant: 32),
            trendLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 252),

            centerTitleLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            centerTitleLabel.centerYAnchor.constraint(equalTo: centerYAnchor, constant: 4),

            centerSubtitleLabel.topAnchor.constraint(equalTo: centerTitleLabel.bottomAnchor, constant: 0),
            centerSubtitleLabel.centerXAnchor.constraint(equalTo: centerXAnchor),

            foundationPercentLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 34),
            foundationPercentLabel.topAnchor.constraint(equalTo: topAnchor, constant: 66),
            foundationPercentLabel.widthAnchor.constraint(equalToConstant: 118),
            foundationPercentLabel.trailingAnchor.constraint(lessThanOrEqualTo: centerXAnchor, constant: -34),

            foundationTitleLabel.topAnchor.constraint(equalTo: foundationPercentLabel.bottomAnchor, constant: 2),
            foundationTitleLabel.centerXAnchor.constraint(equalTo: foundationPercentLabel.centerXAnchor),
            foundationTitleLabel.widthAnchor.constraint(equalTo: foundationPercentLabel.widthAnchor),

            growthPercentLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -34),
            growthPercentLabel.topAnchor.constraint(equalTo: foundationPercentLabel.topAnchor),
            growthPercentLabel.widthAnchor.constraint(equalToConstant: 118),
            growthPercentLabel.leadingAnchor.constraint(greaterThanOrEqualTo: centerXAnchor, constant: 34),

            growthTitleLabel.topAnchor.constraint(equalTo: growthPercentLabel.bottomAnchor, constant: 2),
            growthTitleLabel.centerXAnchor.constraint(equalTo: growthPercentLabel.centerXAnchor),
            growthTitleLabel.widthAnchor.constraint(equalTo: growthPercentLabel.widthAnchor),

            academicsTitleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 34),
            academicsTitleLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -26),
            academicsTitleLabel.widthAnchor.constraint(equalToConstant: 118),
            academicsTitleLabel.trailingAnchor.constraint(lessThanOrEqualTo: centerXAnchor, constant: -34),

            academicsPercentLabel.bottomAnchor.constraint(equalTo: academicsTitleLabel.topAnchor, constant: -2),
            academicsPercentLabel.centerXAnchor.constraint(equalTo: academicsTitleLabel.centerXAnchor),
            academicsPercentLabel.widthAnchor.constraint(equalTo: academicsTitleLabel.widthAnchor),

            responsibilityTitleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -34),
            responsibilityTitleLabel.bottomAnchor.constraint(equalTo: academicsTitleLabel.bottomAnchor),
            responsibilityTitleLabel.widthAnchor.constraint(equalToConstant: 118),
            responsibilityTitleLabel.leadingAnchor.constraint(greaterThanOrEqualTo: centerXAnchor, constant: 34),

            responsibilityPercentLabel.bottomAnchor.constraint(equalTo: responsibilityTitleLabel.topAnchor, constant: -2),
            responsibilityPercentLabel.centerXAnchor.constraint(equalTo: responsibilityTitleLabel.centerXAnchor),
            responsibilityPercentLabel.widthAnchor.constraint(equalTo: responsibilityTitleLabel.widthAnchor)
        ])
    }

    private func updateTraitLabels() {
        let pairs = traitLabelPairs

        for index in pairs.indices {
            let pair = pairs[index]
            guard summaries.indices.contains(index) else {
                pair.title.isHidden = true
                pair.percent.isHidden = true
                continue
            }

            let summary = summaries[index]
            pair.title.isHidden = false
            pair.percent.isHidden = false
            pair.title.text = summary.category.displayTitle
            pair.title.textColor = summary.category.color
            pair.percent.text = "\(Int(summary.percent.rounded()))%"
            pair.percent.textColor = summary.category.color
        }
    }

    private func drawSegments() {
        chartLayers.forEach { $0.removeFromSuperlayer() }
        chartLayers.removeAll()

        guard bounds.width > 0, bounds.height > 0, !summaries.isEmpty else { return }

        let outerRadius = min((bounds.width - 136) / 2, (bounds.height - 190) / 2)
        let radius = max(72, outerRadius - lineWidth / 2)
        guard radius > lineWidth else { return }

        let center = CGPoint(x: bounds.midX, y: bounds.midY + 12)
        let startAngle = -CGFloat.pi
        let slotAngle = (CGFloat.pi * 2) / CGFloat(summaries.count)

        for (index, summary) in summaries.enumerated() {
            let slotStart = startAngle + CGFloat(index) * slotAngle
            let visibleStart = slotStart + gapAngle / 2
            let visibleEnd = slotStart + slotAngle - gapAngle / 2
            let path = UIBezierPath(
                arcCenter: center,
                radius: radius,
                startAngle: visibleStart,
                endAngle: visibleEnd,
                clockwise: true
            )

            let track = CAShapeLayer()
            track.path = path.cgPath
            track.strokeColor = summary.category.color.withAlphaComponent(0.18).cgColor
            track.fillColor = UIColor.clear.cgColor
            track.lineWidth = lineWidth
            track.lineCap = .round
            layer.insertSublayer(track, at: 0)
            chartLayers.append(track)

            let shape = CAShapeLayer()
            shape.path = path.cgPath
            shape.strokeColor = summary.category.color.cgColor
            shape.fillColor = UIColor.clear.cgColor
            shape.lineWidth = lineWidth
            shape.lineCap = .round
            shape.strokeStart = 0
            shape.strokeEnd = CGFloat(max(0, min(summary.percent, 100)) / 100)
            layer.insertSublayer(shape, above: track)
            chartLayers.append(shape)
        }
    }

    private var traitLabelPairs: [(title: UILabel, percent: UILabel)] {
        [
            (foundationTitleLabel, foundationPercentLabel),
            (growthTitleLabel, growthPercentLabel),
            (responsibilityTitleLabel, responsibilityPercentLabel),
            (academicsTitleLabel, academicsPercentLabel)
        ].compactMap { pair in
            guard let title = pair.0, let percent = pair.1 else { return nil }
            return (title, percent)
        }
    }

    private var titleLabels: [UILabel] {
        [
            foundationTitleLabel,
            growthTitleLabel,
            responsibilityTitleLabel,
            academicsTitleLabel
        ].compactMap { $0 }
    }

    private var percentLabels: [UILabel] {
        [
            foundationPercentLabel,
            growthPercentLabel,
            responsibilityPercentLabel,
            academicsPercentLabel
        ].compactMap { $0 }
    }
}
