import UIKit

class CollaborativeActivityStepsViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var headerTitleLabel: UILabel!
    @IBOutlet weak var headerDescriptionLabel: UILabel!
    @IBOutlet weak var cameraButton: UIButton!

   
    
    var activity: CollaborativeActivityList?
    private var steps: [CollaborativeActivitySteps] = []
    private var expandedIndex: Int?

    override func viewDidLoad() {
        super.viewDidLoad()

        headerTitleLabel.text = activity?.title
        headerDescriptionLabel.text = activity?.description

        steps = activity?.steps ?? []

        configureTable()
        configureButton()
    }

    private func configureTable() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.backgroundColor = .systemBackground
        tableView.isOpaque = false
    }

    private func configureButton() {
        cameraButton.setImage(nil, for: .normal)
        cameraButton.setTitle("Capture Moment", for: .normal)
        cameraButton.setTitleColor(.systemBlue, for: .normal)
        cameraButton.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        cameraButton.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.12)
        cameraButton.layer.cornerRadius = 18
        cameraButton.layer.shadowColor = UIColor.systemBlue.cgColor
        cameraButton.layer.shadowOpacity = 0.08
        cameraButton.layer.shadowRadius = 10
        cameraButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        cameraButton.clipsToBounds = false
        cameraButton.contentEdgeInsets = UIEdgeInsets(top: 0, left: 18, bottom: 0, right: 18)
        cameraButton.accessibilityLabel = "Open capture screen"
    }
}

extension CollaborativeActivityStepsViewController: UITableViewDelegate, UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        steps.count
    }

    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "step_cell",
            for: indexPath
        ) as! CollaborativeActivityStepCell

        let isExpanded = expandedIndex == indexPath.row

        cell.configure(
            with: steps[indexPath.row],
            isExpanded: isExpanded
        )

        return cell
    }

    func tableView(_ tableView: UITableView,
                   didSelectRowAt indexPath: IndexPath) {

        tableView.deselectRow(at: indexPath, animated: true)

        if expandedIndex == indexPath.row {
            expandedIndex = nil
        } else {
            expandedIndex = indexPath.row
        }

        tableView.reloadData()
    }

    func tableView(_ tableView: UITableView,
                   heightForRowAt indexPath: IndexPath) -> CGFloat {
        UITableView.automaticDimension
    }
    
    @IBAction func actionButtonTapped(_ sender: UIButton) {
        presentCaptureCoordinator()
    }

    private func presentCaptureCoordinator() {
        let storyboard = UIStoryboard(name: "ScrapbookScreens", bundle: nil)
        guard let scrapbookVC = storyboard.instantiateViewController(
            withIdentifier: "captureScrapbook"
        ) as? ScrapbookViewController else {
            return
        }

        let nav = UINavigationController(rootViewController: scrapbookVC)
        nav.modalPresentationStyle = .overFullScreen
        nav.setNavigationBarHidden(true, animated: false)
        nav.view.backgroundColor = .clear
        nav.modalTransitionStyle = .crossDissolve
        present(nav, animated: true)
    }
    
}
