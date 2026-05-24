//import UIKit
//
//final class TraitChartView: UIView {
//
//    private let centerTitle = UILabel()
//    private let centerSubtitle = UILabel()
//    private let trendLabel = UILabel()
//
//    private var percentageLabels: [UILabel] = []
//    private var categoryViews: [UIView] = []
//    private var summaries: [CategoryProgressSummary] = []
//
//    private let lineWidth: CGFloat = 40
//    private let gapAngle: CGFloat = 0.25
//
//    override init(frame: CGRect) {
//        super.init(frame: frame)
//        setupUI()
//    }
//
//    required init?(coder: NSCoder) {
//        fatalError("init(coder:) has not been implemented")
//    }
//
//    private func setupUI() {
//        centerTitle.font = UIFont.systemFont(ofSize: 34, weight: .heavy)
//        centerTitle.textAlignment = .center
//        centerTitle.textColor = AppTheme.darkGreen
//        centerTitle.translatesAutoresizingMaskIntoConstraints = false
//
//        centerSubtitle.text = "Overall Progress"
//        centerSubtitle.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
//        centerSubtitle.textColor = AppTheme.darkGreen
//        centerSubtitle.textAlignment = .center
//        centerSubtitle.translatesAutoresizingMaskIntoConstraints = false
//
//        trendLabel.text = "Based on completed habit days"
//        trendLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
//        trendLabel.textColor = AppTheme.darkGreen
//        trendLabel.textAlignment = .center
//        trendLabel.backgroundColor = AppTheme.softGreenBackground
//        trendLabel.layer.cornerRadius = 12
//        trendLabel.layer.masksToBounds = true
//        trendLabel.translatesAutoresizingMaskIntoConstraints = false
//
//        addSubview(centerTitle)
//        addSubview(centerSubtitle)
//        addSubview(trendLabel)
//
//        NSLayoutConstraint.activate([
//            centerTitle.centerXAnchor.constraint(equalTo: centerXAnchor),
//            centerTitle.centerYAnchor.constraint(equalTo: centerYAnchor, constant: 45),
//
//            centerSubtitle.topAnchor.constraint(equalTo: centerTitle.bottomAnchor, constant: 4),
//            centerSubtitle.centerXAnchor.constraint(equalTo: centerXAnchor),
//
//            trendLabel.topAnchor.constraint(equalTo: centerSubtitle.bottomAnchor, constant: 10),
//            trendLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
//            trendLabel.heightAnchor.constraint(equalToConstant: 24),
//            trendLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 190)
//        ])
//    }
//
//    override func layoutSubviews() {
//        super.layoutSubviews()
//        drawSegments()
//    }
//
//    func configure(with summaries: [CategoryProgressSummary]) {
//        self.summaries = summaries
//        let avg = summaries.isEmpty ? 0 : summaries.map(\.percent).reduce(0, +) / Double(summaries.count)
//        centerTitle.text = "\(Int(avg.rounded()))%"
//        centerTitle.textColor = AppTheme.progressColor(for: avg)
//        trendLabel.text = summaries.contains(where: { $0.percent > 0 })
//            ? "Based on completed habit days"
//            : "Add and complete habits to fill this"
//        setNeedsLayout()
//    }
//
//    private func drawSegments() {
//        layer.sublayers?.forEach { if $0 is CAShapeLayer { $0.removeFromSuperlayer() } }
//        percentageLabels.forEach { $0.removeFromSuperview() }
//        percentageLabels.removeAll()
//        categoryViews.forEach { $0.removeFromSuperview() }
//        categoryViews.removeAll()
//
//        guard bounds.width > 0, bounds.height > 0, !summaries.isEmpty else { return }
//
//        drawCategoryHeaders()
//
//        let centerOffset: CGFloat = 85
//        let center = CGPoint(x: bounds.midX, y: bounds.midY + centerOffset)
//        let radius = min(bounds.width / 2.4, bounds.height * 0.5)
//
//        let startAngle = CGFloat.pi
//        let totalGapAngle = gapAngle * CGFloat(max(summaries.count - 1, 0))
//        let totalAngle = CGFloat.pi - totalGapAngle
//        let segmentAngle = totalAngle / CGFloat(summaries.count)
//
//        var currentAngle = startAngle
//
//        for summary in summaries {
//            let endAngle = currentAngle + segmentAngle
//            
//            let path = UIBezierPath(
//                arcCenter: center,
//                radius: radius,
//                startAngle: currentAngle,
//                endAngle: endAngle,
//                clockwise: true
//            )
//
//            let track = CAShapeLayer()
//            track.path = path.cgPath
//            track.strokeColor = summary.category.color.withAlphaComponent(0.18).cgColor
//            track.fillColor = UIColor.clear.cgColor
//            track.lineWidth = lineWidth
//            track.lineCap = .round
//            layer.addSublayer(track)
//
//            let shape = CAShapeLayer()
//            shape.path = path.cgPath
//            shape.strokeColor = summary.category.color.cgColor
//            shape.fillColor = UIColor.clear.cgColor
//            shape.lineWidth = lineWidth
//            shape.lineCap = .round
//            shape.strokeStart = 0
//            shape.strokeEnd = CGFloat(max(0, min(summary.percent, 100)) / 100)
//            layer.addSublayer(shape)
//
//            let midAngle = currentAngle + (segmentAngle / 2)
//            let x = center.x + radius * cos(midAngle)
//            let y = center.y + radius * sin(midAngle)
//
//            let label = UILabel()
//            label.text = "\(Int(summary.percent.rounded()))%"
//            label.font = UIFont.systemFont(ofSize: 14, weight: .heavy)
//            label.textColor = AppTheme.darkGreen
//            label.sizeToFit()
//            label.center = CGPoint(x: x, y: y)
//            label.transform = CGAffineTransform(rotationAngle: midAngle + .pi/2)
//
//            addSubview(label)
//            percentageLabels.append(label)
//
//            currentAngle = endAngle + gapAngle
//        }
//    }
//
//    private func drawCategoryHeaders() {
//        let count = CGFloat(summaries.count)
//        guard count > 0 else { return }
//
//        let availableWidth = bounds.width - 32
//        let itemWidth = availableWidth / count
//
//        for (index, summary) in summaries.enumerated() {
//            let container = UIView(frame: CGRect(x: 16 + CGFloat(index) * itemWidth, y: 24, width: itemWidth, height: 80))
//            let title = UILabel()
//            title.text = summary.category.displayTitle
//            title.font = UIFont.systemFont(ofSize: 15, weight: .bold)
//            title.textColor = summary.category.color
//            title.textAlignment = .center
//            title.adjustsFontSizeToFitWidth = true
//            title.minimumScaleFactor = 0.78
//            title.translatesAutoresizingMaskIntoConstraints = false
//
//            container.addSubview(title)
//
//            NSLayoutConstraint.activate([
//                title.topAnchor.constraint(equalTo: container.topAnchor),
//                title.leadingAnchor.constraint(equalTo: container.leadingAnchor),
//                title.trailingAnchor.constraint(equalTo: container.trailingAnchor)
//            ])
//
//            addSubview(container)
//            categoryViews.append(container)
//        }
//    }
//}
