import UIKit

final class TraitChartView: UIView {

    private let centerTitle = UILabel()
    private let centerSubtitle = UILabel()
    private let trendLabel = UILabel()
    private var percentageLabels: [UILabel] = []
    private var categoryViews: [UIView] = []
    private var summaries: [CategoryProgressSummary] = []

    private let lineWidth: CGFloat = 34
    private let gapAngle: CGFloat = 0.25

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        drawSegments()
    }

    func configure(with summaries: [CategoryProgressSummary]) {
        self.summaries = summaries
        let avg = summaries.isEmpty ? 0 : summaries.map(\.percent).reduce(0, +) / Double(summaries.count)
        centerTitle.text = "\(Int(avg.rounded()))%"
        centerTitle.textColor = AppTheme.progressColor(for: avg)
        trendLabel.text = summaries.contains(where: { $0.percent > 0 }) ? "Based on completed habit days" : "Complete habits to fill this"
        setNeedsLayout()
    }

    private func setupUI() {
        backgroundColor = .clear
        centerTitle.font = UIFont.systemFont(ofSize: 34, weight: .heavy)
        centerTitle.textAlignment = .center
        centerTitle.textColor = AppTheme.darkGreen

        centerSubtitle.text = "Overall Progress"
        centerSubtitle.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        centerSubtitle.textColor = AppTheme.darkGreen
        centerSubtitle.textAlignment = .center

        trendLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        trendLabel.textColor = AppTheme.darkGreen
        trendLabel.textAlignment = .center
        trendLabel.backgroundColor = AppTheme.softGreenBackground
        trendLabel.layer.cornerRadius = 12
        trendLabel.layer.masksToBounds = true

        [centerTitle, centerSubtitle, trendLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            addSubview($0)
        }

        NSLayoutConstraint.activate([
            centerTitle.centerXAnchor.constraint(equalTo: centerXAnchor),
            centerTitle.centerYAnchor.constraint(equalTo: centerYAnchor, constant: 40),
            centerSubtitle.topAnchor.constraint(equalTo: centerTitle.bottomAnchor, constant: 4),
            centerSubtitle.centerXAnchor.constraint(equalTo: centerXAnchor),
            trendLabel.topAnchor.constraint(equalTo: centerSubtitle.bottomAnchor, constant: 10),
            trendLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            trendLabel.heightAnchor.constraint(equalToConstant: 24),
            trendLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 190)
        ])
    }

    private func drawSegments() {
        layer.sublayers?.forEach { if $0 is CAShapeLayer { $0.removeFromSuperlayer() } }
        percentageLabels.forEach { $0.removeFromSuperview() }
        categoryViews.forEach { $0.removeFromSuperview() }
        percentageLabels.removeAll()
        categoryViews.removeAll()

        guard bounds.width > 0, bounds.height > 0, !summaries.isEmpty else { return }

        drawCategoryHeaders()

        let center = CGPoint(x: bounds.midX, y: bounds.midY + 70)
        let radius = min(bounds.width / 2.5, bounds.height * 0.48)
        let totalGapAngle = gapAngle * CGFloat(max(summaries.count - 1, 0))
        let segmentAngle = (CGFloat.pi - totalGapAngle) / CGFloat(summaries.count)
        var currentAngle = CGFloat.pi

        for summary in summaries {
            let endAngle = currentAngle + segmentAngle
            let path = UIBezierPath(arcCenter: center, radius: radius, startAngle: currentAngle, endAngle: endAngle, clockwise: true)

            let track = CAShapeLayer()
            track.path = path.cgPath
            track.strokeColor = summary.color.withAlphaComponent(0.18).cgColor
            track.fillColor = UIColor.clear.cgColor
            track.lineWidth = lineWidth
            track.lineCap = .round
            layer.addSublayer(track)

            let shape = CAShapeLayer()
            shape.path = path.cgPath
            shape.strokeColor = summary.color.cgColor
            shape.fillColor = UIColor.clear.cgColor
            shape.lineWidth = lineWidth
            shape.lineCap = .round
            shape.strokeEnd = CGFloat(max(0, min(summary.percent, 100)) / 100)
            layer.addSublayer(shape)

            currentAngle = endAngle + gapAngle
        }
    }

    private func drawCategoryHeaders() {
        let count = CGFloat(summaries.count)
        let itemWidth = (bounds.width - 32) / max(count, 1)

        for (index, summary) in summaries.enumerated() {
            let container = UIView(frame: CGRect(x: 16 + CGFloat(index) * itemWidth, y: 18, width: itemWidth, height: 26))
            let title = UILabel()
            title.text = summary.displayTitle
            title.font = UIFont.systemFont(ofSize: 14, weight: .bold)
            title.textColor = summary.color
            title.textAlignment = .center
            title.adjustsFontSizeToFitWidth = true
            title.translatesAutoresizingMaskIntoConstraints = false

            container.addSubview(title)
            NSLayoutConstraint.activate([
                title.topAnchor.constraint(equalTo: container.topAnchor),
                title.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                title.trailingAnchor.constraint(equalTo: container.trailingAnchor)
            ])

            addSubview(container)
            categoryViews.append(container)
        }
    }
}
