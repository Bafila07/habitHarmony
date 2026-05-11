//import UIKit
//
//final class ParentingAIInsightsViewController: UIViewController {
//
//    private let insightsManager = AIInsightsManager.shared
//
//    private let scrollView = UIScrollView()
//    private let contentStackView = UIStackView()
//    private let headerView = UIView()
//    private let loadingView = UIView()
//    private let loadingIndicator = UIActivityIndicatorView(style: .medium)
//    private let loadingLabel = UILabel()
//    private let insightStackView = UIStackView()
//    private let questionScrollView = UIScrollView()
//    private let questionStackView = UIStackView()
//    private let chatStackView = UIStackView()
//    private let inputBar = UIView()
//    private let messageField = UITextField()
//    private let sendButton = UIButton(type: .system)
//
//    private var inputBottomConstraint: NSLayoutConstraint?
//    private var didLoadInsight = false
//    private var isSending = false {
//        didSet {
//            updateSendingState()
//        }
//    }
//
//    override func viewDidLoad() {
//        super.viewDidLoad()
//
//        title = "Parenting AI"
//        view.backgroundColor = AppTheme.background
//        navigationItem.rightBarButtonItem = UIBarButtonItem(
//            barButtonSystemItem: .close,
//            target: self,
//            action: #selector(closeTapped)
//        )
//
//        setupInputBar()
//        setupScrollView()
//        setupHeader()
//        setupLoadingView()
//        setupInsightStack()
//        setupQuestionChips()
//        setupChatStack()
//        observeKeyboard()
//
//        Task { await loadInitialInsights() }
//    }
//
//    deinit {
//        NotificationCenter.default.removeObserver(self)
//    }
//
//    private func setupScrollView() {
//        scrollView.translatesAutoresizingMaskIntoConstraints = false
//        scrollView.alwaysBounceVertical = true
//        scrollView.showsVerticalScrollIndicator = false
//        view.addSubview(scrollView)
//
//        contentStackView.axis = .vertical
//        contentStackView.alignment = .fill
//        contentStackView.spacing = 14
//        contentStackView.isLayoutMarginsRelativeArrangement = true
//        contentStackView.layoutMargins = UIEdgeInsets(top: 16, left: 16, bottom: 18, right: 16)
//        contentStackView.translatesAutoresizingMaskIntoConstraints = false
//        scrollView.addSubview(contentStackView)
//
//        NSLayoutConstraint.activate([
//            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
//            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
//            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
//            scrollView.bottomAnchor.constraint(equalTo: inputBar.topAnchor),
//
//            contentStackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
//            contentStackView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
//            contentStackView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
//            contentStackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
//            contentStackView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
//        ])
//    }
//
//    private func setupHeader() {
//        headerView.backgroundColor = AppTheme.cardBackground
//        headerView.layer.cornerRadius = 24
//        headerView.layer.cornerCurve = .continuous
//        headerView.layer.borderWidth = 1
//        headerView.layer.borderColor = AppTheme.cardBorder.cgColor
//        headerView.layer.shadowColor = UIColor.black.cgColor
//        headerView.layer.shadowOpacity = 0.035
//        headerView.layer.shadowRadius = 16
//        headerView.layer.shadowOffset = CGSize(width: 0, height: 8)
//        headerView.translatesAutoresizingMaskIntoConstraints = false
//        contentStackView.addArrangedSubview(headerView)
//
//        let iconContainer = UIView()
//        iconContainer.backgroundColor = UIColor(red: 1.0, green: 0.95, blue: 0.72, alpha: 1.0)
//        iconContainer.layer.cornerRadius = 23
//        iconContainer.layer.shadowColor = UIColor(red: 0.95, green: 0.66, blue: 0.14, alpha: 1.0).cgColor
//        iconContainer.layer.shadowOpacity = 0.24
//        iconContainer.layer.shadowRadius = 14
//        iconContainer.layer.shadowOffset = CGSize(width: 0, height: 5)
//        iconContainer.translatesAutoresizingMaskIntoConstraints = false
//
//        let icon = UIImageView(image: UIImage(systemName: "lightbulb.fill"))
//        icon.tintColor = UIColor(red: 0.84, green: 0.48, blue: 0.04, alpha: 1.0)
//        icon.contentMode = .scaleAspectFit
//        icon.translatesAutoresizingMaskIntoConstraints = false
//        iconContainer.addSubview(icon)
//
//        let titleLabel = UILabel()
//        titleLabel.text = "Parenting guidance"
//        titleLabel.font = UIFont.systemFont(ofSize: 20, weight: .heavy)
//        titleLabel.textColor = AppTheme.darkGreen
//        titleLabel.translatesAutoresizingMaskIntoConstraints = false
//
//        let subtitleLabel = UILabel()
//        subtitleLabel.text = "Habit patterns, trait growth, and tiny next steps."
//        subtitleLabel.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
//        subtitleLabel.textColor = AppTheme.mutedText
//        subtitleLabel.numberOfLines = 2
//        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
//
//        headerView.addSubview(iconContainer)
//        headerView.addSubview(titleLabel)
//        headerView.addSubview(subtitleLabel)
//
//        NSLayoutConstraint.activate([
//            headerView.heightAnchor.constraint(greaterThanOrEqualToConstant: 92),
//
//            iconContainer.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
//            iconContainer.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
//            iconContainer.widthAnchor.constraint(equalToConstant: 46),
//            iconContainer.heightAnchor.constraint(equalToConstant: 46),
//
//            icon.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
//            icon.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
//            icon.widthAnchor.constraint(equalToConstant: 22),
//            icon.heightAnchor.constraint(equalToConstant: 22),
//
//            titleLabel.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 18),
//            titleLabel.leadingAnchor.constraint(equalTo: iconContainer.trailingAnchor, constant: 14),
//            titleLabel.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -16),
//
//            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
//            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
//            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
//            subtitleLabel.bottomAnchor.constraint(lessThanOrEqualTo: headerView.bottomAnchor, constant: -16)
//        ])
//    }
//
//    private func setupLoadingView() {
//        loadingView.backgroundColor = AppTheme.cardBackground
//        loadingView.layer.cornerRadius = 20
//        loadingView.layer.cornerCurve = .continuous
//        loadingView.layer.borderWidth = 1
//        loadingView.layer.borderColor = AppTheme.cardBorder.cgColor
//        loadingView.translatesAutoresizingMaskIntoConstraints = false
//        contentStackView.addArrangedSubview(loadingView)
//
//        loadingIndicator.color = AppTheme.primaryGreen
//        loadingIndicator.startAnimating()
//        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
//
//        loadingLabel.text = "Reading habit patterns..."
//        loadingLabel.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
//        loadingLabel.textColor = AppTheme.darkGreen
//        loadingLabel.translatesAutoresizingMaskIntoConstraints = false
//
//        loadingView.addSubview(loadingIndicator)
//        loadingView.addSubview(loadingLabel)
//
//        NSLayoutConstraint.activate([
//            loadingView.heightAnchor.constraint(equalToConstant: 86),
//
//            loadingIndicator.leadingAnchor.constraint(equalTo: loadingView.leadingAnchor, constant: 18),
//            loadingIndicator.centerYAnchor.constraint(equalTo: loadingView.centerYAnchor),
//
//            loadingLabel.leadingAnchor.constraint(equalTo: loadingIndicator.trailingAnchor, constant: 12),
//            loadingLabel.centerYAnchor.constraint(equalTo: loadingView.centerYAnchor),
//            loadingLabel.trailingAnchor.constraint(equalTo: loadingView.trailingAnchor, constant: -18)
//        ])
//    }
//
//    private func setupInsightStack() {
//        insightStackView.axis = .vertical
//        insightStackView.alignment = .fill
//        insightStackView.spacing = 12
//        insightStackView.alpha = 0
//        insightStackView.isHidden = true
//        insightStackView.translatesAutoresizingMaskIntoConstraints = false
//        contentStackView.addArrangedSubview(insightStackView)
//    }
//
//    private func setupQuestionChips() {
//        questionScrollView.showsHorizontalScrollIndicator = false
//        questionScrollView.alpha = 0
//        questionScrollView.isHidden = true
//        questionScrollView.translatesAutoresizingMaskIntoConstraints = false
//        contentStackView.addArrangedSubview(questionScrollView)
//
//        questionStackView.axis = .horizontal
//        questionStackView.alignment = .fill
//        questionStackView.spacing = 8
//        questionStackView.translatesAutoresizingMaskIntoConstraints = false
//        questionScrollView.addSubview(questionStackView)
//
//        NSLayoutConstraint.activate([
//            questionScrollView.heightAnchor.constraint(equalToConstant: 40),
//
//            questionStackView.topAnchor.constraint(equalTo: questionScrollView.contentLayoutGuide.topAnchor),
//            questionStackView.leadingAnchor.constraint(equalTo: questionScrollView.contentLayoutGuide.leadingAnchor),
//            questionStackView.trailingAnchor.constraint(equalTo: questionScrollView.contentLayoutGuide.trailingAnchor),
//            questionStackView.bottomAnchor.constraint(equalTo: questionScrollView.contentLayoutGuide.bottomAnchor),
//            questionStackView.heightAnchor.constraint(equalTo: questionScrollView.frameLayoutGuide.heightAnchor)
//        ])
//    }
//
//    private func setupChatStack() {
//        chatStackView.axis = .vertical
//        chatStackView.alignment = .fill
//        chatStackView.spacing = 10
//        chatStackView.alpha = 0
//        chatStackView.isHidden = true
//        chatStackView.translatesAutoresizingMaskIntoConstraints = false
//        contentStackView.addArrangedSubview(chatStackView)
//    }
//
//    private func setupInputBar() {
//        inputBar.backgroundColor = AppTheme.cardBackground
//        inputBar.layer.borderWidth = 1
//        inputBar.layer.borderColor = AppTheme.cardBorder.cgColor
//        inputBar.layer.shadowColor = UIColor.black.cgColor
//        inputBar.layer.shadowOpacity = 0.06
//        inputBar.layer.shadowRadius = 12
//        inputBar.layer.shadowOffset = CGSize(width: 0, height: -4)
//        inputBar.translatesAutoresizingMaskIntoConstraints = false
//        view.addSubview(inputBar)
//
//        messageField.placeholder = "Ask a parenting question"
//        messageField.font = UIFont.systemFont(ofSize: 15, weight: .medium)
//        messageField.textColor = AppTheme.darkGreen
//        messageField.backgroundColor = AppTheme.softGreenBackground
//        messageField.layer.cornerRadius = 20
//        messageField.layer.cornerCurve = .continuous
//        messageField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 1))
//        messageField.leftViewMode = .always
//        messageField.returnKeyType = .send
//        messageField.delegate = self
//        messageField.translatesAutoresizingMaskIntoConstraints = false
//
//        let config = UIImage.SymbolConfiguration(pointSize: 15, weight: .bold)
//        sendButton.setImage(UIImage(systemName: "arrow.up", withConfiguration: config), for: .normal)
//        sendButton.tintColor = .white
//        sendButton.backgroundColor = AppTheme.darkGreen
//        sendButton.layer.cornerRadius = 20
//        sendButton.layer.cornerCurve = .continuous
//        sendButton.addTarget(self, action: #selector(sendTapped), for: .touchUpInside)
//        sendButton.translatesAutoresizingMaskIntoConstraints = false
//
//        inputBar.addSubview(messageField)
//        inputBar.addSubview(sendButton)
//
//        inputBottomConstraint = inputBar.bottomAnchor.constraint(equalTo: view.bottomAnchor)
//        inputBottomConstraint?.isActive = true
//
//        NSLayoutConstraint.activate([
//            inputBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
//            inputBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
//            inputBar.heightAnchor.constraint(equalToConstant: 76),
//
//            messageField.leadingAnchor.constraint(equalTo: inputBar.leadingAnchor, constant: 16),
//            messageField.topAnchor.constraint(equalTo: inputBar.topAnchor, constant: 12),
//            messageField.heightAnchor.constraint(equalToConstant: 42),
//
//            sendButton.leadingAnchor.constraint(equalTo: messageField.trailingAnchor, constant: 10),
//            sendButton.trailingAnchor.constraint(equalTo: inputBar.trailingAnchor, constant: -16),
//            sendButton.centerYAnchor.constraint(equalTo: messageField.centerYAnchor),
//            sendButton.widthAnchor.constraint(equalToConstant: 42),
//            sendButton.heightAnchor.constraint(equalToConstant: 42)
//        ])
//    }
//
//    private func observeKeyboard() {
//        NotificationCenter.default.addObserver(
//            self,
//            selector: #selector(keyboardWillChangeFrame(_:)),
//            name: UIResponder.keyboardWillChangeFrameNotification,
//            object: nil
//        )
//        NotificationCenter.default.addObserver(
//            self,
//            selector: #selector(keyboardWillHide(_:)),
//            name: UIResponder.keyboardWillHideNotification,
//            object: nil
//        )
//    }
//
//    private func loadInitialInsights() async {
//        guard !didLoadInsight else { return }
//        didLoadInsight = true
//
//        let insight = await insightsManager.generateInitialInsights()
//        showInitialInsight(insight)
//    }
//
//    private func showInitialInsight(_ insight: ParentingAIInitialInsight) {
//        loadingIndicator.stopAnimating()
//
//        insightStackView.removeAllArrangedSubviews()
//        questionStackView.removeAllArrangedSubviews()
//        chatStackView.removeAllArrangedSubviews()
//
//        insightStackView.addArrangedSubview(makeHeadlineCard(for: insight))
//        insight.cards.forEach { card in
//            insightStackView.addArrangedSubview(makeInsightCard(card))
//        }
//
//        if let note = insight.availabilityNote, !note.isEmpty {
//            insightStackView.addArrangedSubview(makeNoteCard(note))
//        }
//
//        insight.suggestedQuestions.forEach { question in
//            questionStackView.addArrangedSubview(makeQuestionButton(title: question))
//        }
//
//        appendMessage(
//            ParentingAIMessage(
//                role: .assistant,
//                text: insight.summary
//            ),
//            animated: false
//        )
//
//        insightStackView.isHidden = false
//        questionScrollView.isHidden = false
//        chatStackView.isHidden = false
//
//        UIView.animate(
//            withDuration: 0.34,
//            delay: 0,
//            options: [.curveEaseInOut],
//            animations: {
//                self.loadingView.alpha = 0
//            },
//            completion: { _ in
//                self.loadingView.isHidden = true
//                UIView.animate(
//                    withDuration: 0.42,
//                    delay: 0,
//                    usingSpringWithDamping: 0.86,
//                    initialSpringVelocity: 0.18,
//                    options: [.curveEaseOut],
//                    animations: {
//                        self.insightStackView.alpha = 1
//                        self.questionScrollView.alpha = 1
//                        self.chatStackView.alpha = 1
//                    }
//                )
//            }
//        )
//    }
//
//    private func makeHeadlineCard(for insight: ParentingAIInitialInsight) -> UIView {
//        let card = softCard(cornerRadius: 22)
//
//        let titleLabel = UILabel()
//        titleLabel.text = insight.headline
//        titleLabel.font = UIFont.systemFont(ofSize: 21, weight: .heavy)
//        titleLabel.textColor = AppTheme.darkGreen
//        titleLabel.numberOfLines = 2
//        titleLabel.translatesAutoresizingMaskIntoConstraints = false
//
//        let summaryLabel = UILabel()
//        summaryLabel.text = insight.summary
//        summaryLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
//        summaryLabel.textColor = AppTheme.mutedText
//        summaryLabel.numberOfLines = 0
//        summaryLabel.translatesAutoresizingMaskIntoConstraints = false
//
//        card.addSubview(titleLabel)
//        card.addSubview(summaryLabel)
//
//        NSLayoutConstraint.activate([
//            titleLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
//            titleLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
//            titleLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
//
//            summaryLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
//            summaryLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
//            summaryLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
//            summaryLabel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
//        ])
//
//        return card
//    }
//
//    private func makeInsightCard(_ cardData: ParentingInsightCard) -> UIView {
//        let card = softCard(cornerRadius: 18)
//
//        let accent = UIView()
//        accent.backgroundColor = cardData.tintColor
//        accent.layer.cornerRadius = 5
//        accent.translatesAutoresizingMaskIntoConstraints = false
//
//        let titleLabel = UILabel()
//        titleLabel.text = cardData.title
//        titleLabel.font = UIFont.systemFont(ofSize: 15, weight: .heavy)
//        titleLabel.textColor = AppTheme.darkGreen
//        titleLabel.translatesAutoresizingMaskIntoConstraints = false
//
//        let messageLabel = UILabel()
//        messageLabel.text = cardData.message
//        messageLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
//        messageLabel.textColor = AppTheme.mutedText
//        messageLabel.numberOfLines = 0
//        messageLabel.translatesAutoresizingMaskIntoConstraints = false
//
//        card.addSubview(accent)
//        card.addSubview(titleLabel)
//        card.addSubview(messageLabel)
//
//        NSLayoutConstraint.activate([
//            accent.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
//            accent.topAnchor.constraint(equalTo: card.topAnchor, constant: 15),
//            accent.widthAnchor.constraint(equalToConstant: 10),
//            accent.heightAnchor.constraint(equalToConstant: 10),
//
//            titleLabel.leadingAnchor.constraint(equalTo: accent.trailingAnchor, constant: 10),
//            titleLabel.centerYAnchor.constraint(equalTo: accent.centerYAnchor),
//            titleLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
//
//            messageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 7),
//            messageLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
//            messageLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
//            messageLabel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -15)
//        ])
//
//        return card
//    }
//
//    private func makeNoteCard(_ note: String) -> UIView {
//        let card = softCard(cornerRadius: 16)
//        card.backgroundColor = UIColor(red: 1.0, green: 0.96, blue: 0.84, alpha: 1.0)
//
//        let label = UILabel()
//        label.text = note
//        label.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
//        label.textColor = UIColor(red: 0.55, green: 0.36, blue: 0.05, alpha: 1.0)
//        label.numberOfLines = 0
//        label.translatesAutoresizingMaskIntoConstraints = false
//        card.addSubview(label)
//
//        NSLayoutConstraint.activate([
//            label.topAnchor.constraint(equalTo: card.topAnchor, constant: 12),
//            label.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
//            label.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
//            label.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -12)
//        ])
//
//        return card
//    }
//
//    private func makeQuestionButton(title: String) -> UIButton {
//        var configuration = UIButton.Configuration.filled()
//        configuration.title = title
//        configuration.baseForegroundColor = AppTheme.darkGreen
//        configuration.baseBackgroundColor = AppTheme.primaryGreen.withAlphaComponent(0.14)
//        configuration.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12)
//        configuration.cornerStyle = .capsule
//
//        let button = UIButton(type: .system)
//        button.configuration = configuration
//        button.titleLabel?.font = UIFont.systemFont(ofSize: 12, weight: .bold)
//        button.addTarget(self, action: #selector(questionChipTapped(_:)), for: .touchUpInside)
//        return button
//    }
//
//    private func softCard(cornerRadius: CGFloat) -> UIView {
//        let card = UIView()
//        card.backgroundColor = AppTheme.cardBackground
//        card.layer.cornerRadius = cornerRadius
//        card.layer.cornerCurve = .continuous
//        card.layer.borderWidth = 1
//        card.layer.borderColor = AppTheme.cardBorder.cgColor
//        card.layer.shadowColor = UIColor.black.cgColor
//        card.layer.shadowOpacity = 0.025
//        card.layer.shadowRadius = 12
//        card.layer.shadowOffset = CGSize(width: 0, height: 5)
//        card.translatesAutoresizingMaskIntoConstraints = false
//        return card
//    }
//
//    private func appendMessage(_ message: ParentingAIMessage, animated: Bool = true) {
//        let row = UIView()
//        row.translatesAutoresizingMaskIntoConstraints = false
//
//        let bubble = ChatBubbleLabel()
//        bubble.text = message.text
//        bubble.font = UIFont.systemFont(ofSize: 14, weight: .medium)
//        bubble.numberOfLines = 0
//        bubble.layer.cornerRadius = 17
//        bubble.layer.cornerCurve = .continuous
//        bubble.clipsToBounds = true
//        bubble.translatesAutoresizingMaskIntoConstraints = false
//
//        switch message.role {
//        case .parent:
//            bubble.textColor = .white
//            bubble.backgroundColor = AppTheme.darkGreen
//        case .assistant:
//            bubble.textColor = AppTheme.darkGreen
//            bubble.backgroundColor = AppTheme.softGreenBackground
//        }
//
//        row.addSubview(bubble)
//        chatStackView.addArrangedSubview(row)
//
//        let maxWidth = bubble.widthAnchor.constraint(
//            lessThanOrEqualTo: row.widthAnchor,
//            multiplier: 0.82
//        )
//        maxWidth.priority = .required
//
//        var constraints = [
//            bubble.topAnchor.constraint(equalTo: row.topAnchor),
//            bubble.bottomAnchor.constraint(equalTo: row.bottomAnchor),
//            bubble.widthAnchor.constraint(greaterThanOrEqualToConstant: 90),
//            maxWidth
//        ]
//
//        if message.role == .parent {
//            constraints.append(bubble.trailingAnchor.constraint(equalTo: row.trailingAnchor))
//            constraints.append(bubble.leadingAnchor.constraint(greaterThanOrEqualTo: row.leadingAnchor, constant: 40))
//        } else {
//            constraints.append(bubble.leadingAnchor.constraint(equalTo: row.leadingAnchor))
//            constraints.append(bubble.trailingAnchor.constraint(lessThanOrEqualTo: row.trailingAnchor, constant: -40))
//        }
//
//        NSLayoutConstraint.activate(constraints)
//
//        bubble.setContentCompressionResistancePriority(.required, for: .vertical)
//
//        if animated {
//            row.alpha = 0
//            row.transform = CGAffineTransform(translationX: 0, y: 8)
//            UIView.animate(
//                withDuration: 0.24,
//                delay: 0,
//                options: [.curveEaseOut],
//                animations: {
//                    row.alpha = 1
//                    row.transform = .identity
//                }
//            )
//        }
//
//        view.layoutIfNeeded()
//        scrollToBottom()
//    }
//
//    private func sendQuestion(_ question: String) {
//        let trimmed = question.trimmingCharacters(in: .whitespacesAndNewlines)
//        guard !trimmed.isEmpty, !isSending else { return }
//
//        messageField.text = nil
//        appendMessage(ParentingAIMessage(role: .parent, text: trimmed))
//        isSending = true
//
//        let thinkingMessage = ParentingAIMessage(role: .assistant, text: "Thinking through the habit pattern...")
//        appendMessage(thinkingMessage)
//        let thinkingRow = chatStackView.arrangedSubviews.last
//
//        Task {
//            let reply = await insightsManager.ask(trimmed)
//            if let thinkingRow {
//                chatStackView.removeArrangedSubview(thinkingRow)
//                thinkingRow.removeFromSuperview()
//            }
//            appendMessage(ParentingAIMessage(role: .assistant, text: reply))
//            isSending = false
//        }
//    }
//
//    private func updateSendingState() {
//        sendButton.isEnabled = !isSending
//        messageField.isEnabled = !isSending
//        UIView.animate(withDuration: 0.2) {
//            self.sendButton.alpha = self.isSending ? 0.55 : 1
//        }
//    }
//
//    private func scrollToBottom() {
//        DispatchQueue.main.async {
//            let offsetY = max(
//                -self.scrollView.adjustedContentInset.top,
//                self.scrollView.contentSize.height - self.scrollView.bounds.height + self.scrollView.adjustedContentInset.bottom
//            )
//            self.scrollView.setContentOffset(CGPoint(x: 0, y: offsetY), animated: true)
//        }
//    }
//
//    @objc private func closeTapped() {
//        dismiss(animated: true)
//    }
//
//    @objc private func sendTapped() {
//        sendQuestion(messageField.text ?? "")
//    }
//
//    @objc private func questionChipTapped(_ sender: UIButton) {
//        sendQuestion(sender.configuration?.title ?? sender.currentTitle ?? "")
//    }
//
//    @objc private func keyboardWillChangeFrame(_ notification: Notification) {
//        guard let userInfo = notification.userInfo,
//              let frame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
//            return
//        }
//
//        let convertedFrame = view.convert(frame, from: nil)
//        let overlap = max(0, view.bounds.maxY - convertedFrame.minY)
//        inputBottomConstraint?.constant = -overlap
//        animateKeyboardChange(notification)
//    }
//
//    @objc private func keyboardWillHide(_ notification: Notification) {
//        inputBottomConstraint?.constant = 0
//        animateKeyboardChange(notification)
//    }
//
//    private func animateKeyboardChange(_ notification: Notification) {
//        let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? TimeInterval ?? 0.25
//        let curveRaw = notification.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt ?? 0
//        let options = UIView.AnimationOptions(rawValue: curveRaw << 16)
//
//        UIView.animate(withDuration: duration, delay: 0, options: options) {
//            self.view.layoutIfNeeded()
//        }
//    }
//}
//
//extension ParentingAIInsightsViewController: UITextFieldDelegate {
//    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
//        sendQuestion(textField.text ?? "")
//        return true
//    }
//}
//
//private extension UIStackView {
//    func removeAllArrangedSubviews() {
//        arrangedSubviews.forEach { view in
//            removeArrangedSubview(view)
//            view.removeFromSuperview()
//        }
//    }
//}
//
//private final class ChatBubbleLabel: UILabel {
//    private let textInsets = UIEdgeInsets(top: 10, left: 13, bottom: 10, right: 13)
//
//    override func drawText(in rect: CGRect) {
//        super.drawText(in: rect.inset(by: textInsets))
//    }
//
//    override var intrinsicContentSize: CGSize {
//        let size = super.intrinsicContentSize
//        return CGSize(
//            width: size.width + textInsets.left + textInsets.right,
//            height: size.height + textInsets.top + textInsets.bottom
//        )
//    }
//
//    override func sizeThatFits(_ size: CGSize) -> CGSize {
//        let adjustedSize = CGSize(
//            width: size.width - textInsets.left - textInsets.right,
//            height: size.height - textInsets.top - textInsets.bottom
//        )
//        let fittingSize = super.sizeThatFits(adjustedSize)
//        return CGSize(
//            width: fittingSize.width + textInsets.left + textInsets.right,
//            height: fittingSize.height + textInsets.top + textInsets.bottom
//        )
//    }
//}
