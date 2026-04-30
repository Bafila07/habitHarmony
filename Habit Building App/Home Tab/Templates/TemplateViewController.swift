import UIKit

final class TemplateViewController: UIViewController {

    @IBOutlet private weak var collectionView: UICollectionView!

    private let templates = [
        "template0", "template1", "template2", "template3", "template4", "template5",
        "template6", "template7", "template8", "template9", "template10", "template11",
        "template12", "template13", "template14", "template15", "template16", "template17",
        "template18", "template19", "template20", "template21", "template22", "template23",
        "template24", "template25"
    ]

    private var selectedTemplate: UIImage?
    private var selectedIndexPath: IndexPath?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupCollectionView()
    }

    private func setupCollectionView() {
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(
            UINib(nibName: "TemplatePreviewCell", bundle: nil),
            forCellWithReuseIdentifier: "TemplatePreviewCell"
        )
    }

    @IBAction private func shareTapped(_ sender: UIBarButtonItem) {
        guard let template = selectedTemplate else {
            print("Select template first")
            return
        }

        let habits = HabitDataModel.shared.getUserAddedHabits()
        print("Fetched habits:", habits.count)

        let image = generateImage(template: template, habits: habits)
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyboard.instantiateViewController(
            withIdentifier: "PreviewViewController"
        ) as! PreviewViewController

        vc.previewImage = image
        navigationController?.pushViewController(vc, animated: true)
    }

    private func generateImage(template: UIImage, habits: [Habit]) -> UIImage {
        let size = CGSize(width: 595, height: 842)
        let renderer = UIGraphicsImageRenderer(size: size)

        return renderer.image { _ in
            template.draw(in: CGRect(origin: .zero, size: size))
            drawTitle(in: size)
            drawHabits(habits, in: size)
        }
    }

    private func drawTitle(in size: CGSize) {
        let margin: CGFloat = 78
        let childName = UserDefaults.standard.string(forKey: "childName")?.trimmingCharacters(
            in: .whitespacesAndNewlines
        ) ?? ""
        let parentGender = (UserDefaults.standard.string(forKey: "parentGender") ?? "")
            .lowercased()

        let parentTitle: String
        switch parentGender {
        case "male":
            parentTitle = "papa"
        case "female":
            parentTitle = "mummy"
        default:
            parentTitle = "parent"
        }

        let headline = childName.isEmpty ? "Habits" : "Habits for \(childName)"
        let subtitle = "Created by \(parentTitle)"

        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center

        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 34),
            .foregroundColor: UIColor.black,
            .paragraphStyle: paragraphStyle
        ]

        let subtitleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 15, weight: .medium),
            .foregroundColor: UIColor.darkGray,
            .paragraphStyle: paragraphStyle
        ]

        headline.draw(
            in: CGRect(x: margin, y: 92, width: size.width - 2 * margin, height: 42),
            withAttributes: titleAttributes
        )

        subtitle.draw(
            in: CGRect(x: margin, y: 136, width: size.width - 2 * margin, height: 22),
            withAttributes: subtitleAttributes
        )
    }

    private func drawHabits(_ habits: [Habit], in size: CGSize) {
        let textAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 26, weight: .medium),
            .foregroundColor: UIColor.black
        ]

        let margin: CGFloat = 92
        let boxSize: CGFloat = 32
        let spacing: CGFloat = 10
        var y: CGFloat = 196

        for (index, habit) in habits.enumerated() {
            let textX = margin
            let text = "\(index + 1). \(habit.title)"

            text.draw(at: CGPoint(x: textX, y: y), withAttributes: textAttributes)
            y += 42

            drawCheckboxes(
                for: habit.assignedDates,
                startingAt: CGPoint(x: textX, y: y),
                boxSize: boxSize,
                spacing: spacing
            )

            y += 52

            if y > size.height - 104 {
                break
            }
        }
    }

    private func drawCheckboxes(
        for dates: [Date],
        startingAt origin: CGPoint,
        boxSize: CGFloat,
        spacing: CGFloat
    ) {
        for (index, date) in dates.prefix(7).enumerated() {
            let x = origin.x + CGFloat(index) * (boxSize + spacing)
            let rect = CGRect(x: x, y: origin.y, width: boxSize, height: boxSize)
            let path = UIBezierPath(roundedRect: rect, cornerRadius: 5)

            UIColor.black.setStroke()
            path.lineWidth = 1.5
            path.stroke()

            drawDayInitial(for: date, in: rect)
        }
    }

    private func drawDayInitial(for date: Date, in rect: CGRect) {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center

        let dayAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 15, weight: .semibold),
            .foregroundColor: UIColor.gray,
            .paragraphStyle: paragraphStyle
        ]

        dayInitial(from: date).draw(in: rect, withAttributes: dayAttributes)
    }

    private func dayInitial(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "E"

        switch formatter.string(from: date) {
        case "Mon":
            return "M"
        case "Tue":
            return "T"
        case "Wed":
            return "W"
        case "Thu":
            return "T"
        case "Fri":
            return "F"
        case "Sat":
            return "S"
        case "Sun":
            return "S"
        default:
            return ""
        }
    }
}

// MARK: - UICollectionViewDataSource

extension TemplateViewController: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return templates.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "TemplatePreviewCell",
            for: indexPath
        ) as! TemplatePreviewCell

        let imageName = templates[indexPath.item]
        if let image = UIImage(named: imageName) {
            cell.configure(template: image)
        }

        configureSelectionState(for: cell, at: indexPath)
        return cell
    }

    private func configureSelectionState(for cell: UICollectionViewCell, at indexPath: IndexPath) {
        if indexPath == selectedIndexPath {
            UIView.animate(withDuration: 0.2) {
                cell.transform = CGAffineTransform(scaleX: 1.12, y: 1.12)
            }
        } else {
            cell.transform = .identity
            cell.layer.borderWidth = 0
        }

        cell.layer.shadowOpacity = 0.3
        cell.layer.shadowRadius = 6
        cell.layer.shadowOffset = CGSize(width: 0, height: 4)
    }
}

// MARK: - UICollectionViewDelegate

extension TemplateViewController: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let name = templates[indexPath.item]
        selectedTemplate = UIImage(named: name)
        selectedIndexPath = indexPath
        collectionView.reloadData()
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension TemplateViewController: UICollectionViewDelegateFlowLayout {

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let padding: CGFloat = 10
        let totalSpacing = padding * 3
        let width = (collectionView.frame.width - totalSpacing) / 2

        return CGSize(width: width, height: width)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumInteritemSpacingForSectionAt section: Int
    ) -> CGFloat {
        return 10
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumLineSpacingForSectionAt section: Int
    ) -> CGFloat {
        return 10
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        insetForSectionAt section: Int
    ) -> UIEdgeInsets {
        return UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
    }
}
