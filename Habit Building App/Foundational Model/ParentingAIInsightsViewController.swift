import UIKit

private enum ParentingAIMessageRole {
    case parent
    case assistant
}

private struct ParentingAIMessage {
    let role: ParentingAIMessageRole
    let text: String
}

final class ParentingAIInsightsViewController: UIViewController {

    private let modelService = FoundationModelService.shared
    private let progressManager = ProgressManager.shared

    private let scrollView = UIScrollView()
    private let contentStackView = UIStackView()
    private let chatStackView = UIStackView()
    private let inputBar = UIView()
    private let messageField = UITextField()
    private let sendButton = UIButton(type: .system)
    private let suggestionsStackView = UIStackView()

    private var inputBottomConstraint: NSLayoutConstraint?
    private var isSending = false {
        didSet { updateSendingState() }
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Habit Coach"
        view.backgroundColor = AppTheme.background
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(closeTapped)
        )

        setupInputBar()
        setupScrollView()
        setupHeader()
        setupSuggestions()
        setupChatStack()
        observeKeyboard()
        seedConversation()

        modelService.prewarm(instructions: instructions)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)

        contentStackView.axis = .vertical
        contentStackView.spacing = 14
        contentStackView.isLayoutMarginsRelativeArrangement = true
        contentStackView.layoutMargins = UIEdgeInsets(top: 16, left: 16, bottom: 18, right: 16)
        contentStackView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStackView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: inputBar.topAnchor),

            contentStackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentStackView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentStackView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentStackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentStackView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
        ])
    }

    private func setupHeader() {
        let headerView = UIView()
        headerView.backgroundColor = AppTheme.cardBackground
        headerView.layer.cornerRadius = 22
        headerView.layer.cornerCurve = .continuous
        headerView.layer.borderWidth = 1
        headerView.layer.borderColor = AppTheme.cardBorder.cgColor
        headerView.translatesAutoresizingMaskIntoConstraints = false
        contentStackView.addArrangedSubview(headerView)

        let iconContainer = UIView()
        iconContainer.backgroundColor = UIColor(red: 1.0, green: 0.95, blue: 0.72, alpha: 1.0)
        iconContainer.layer.cornerRadius = 22
        iconContainer.translatesAutoresizingMaskIntoConstraints = false

        let icon = UIImageView(image: UIImage(systemName: "lightbulb.fill"))
        icon.tintColor = UIColor(red: 0.84, green: 0.48, blue: 0.04, alpha: 1.0)
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false
        iconContainer.addSubview(icon)

        let titleLabel = UILabel()
        titleLabel.text = "Habit guidance"
        titleLabel.font = UIFont.systemFont(ofSize: 20, weight: .heavy)
        titleLabel.textColor = AppTheme.darkGreen
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let subtitleLabel = UILabel()
        subtitleLabel.text = "Ask about progress, missed days, rewards, or what to try next."
        subtitleLabel.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        subtitleLabel.textColor = AppTheme.mutedText
        subtitleLabel.numberOfLines = 2
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false

        headerView.addSubview(iconContainer)
        headerView.addSubview(titleLabel)
        headerView.addSubview(subtitleLabel)

        NSLayoutConstraint.activate([
            headerView.heightAnchor.constraint(greaterThanOrEqualToConstant: 92),

            iconContainer.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            iconContainer.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            iconContainer.widthAnchor.constraint(equalToConstant: 44),
            iconContainer.heightAnchor.constraint(equalToConstant: 44),

            icon.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            icon.widthAnchor.constraint(equalToConstant: 22),
            icon.heightAnchor.constraint(equalToConstant: 22),

            titleLabel.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 18),
            titleLabel.leadingAnchor.constraint(equalTo: iconContainer.trailingAnchor, constant: 14),
            titleLabel.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -16),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            subtitleLabel.bottomAnchor.constraint(lessThanOrEqualTo: headerView.bottomAnchor, constant: -16)
        ])
    }

    private func setupSuggestions() {
        suggestionsStackView.axis = .horizontal
        suggestionsStackView.spacing = 8
        suggestionsStackView.distribution = .fillEqually
        suggestionsStackView.translatesAutoresizingMaskIntoConstraints = false
        contentStackView.addArrangedSubview(suggestionsStackView)

        [
            "What needs attention?",
            "Suggest this week",
            "Explain progress"
        ].forEach { title in
            suggestionsStackView.addArrangedSubview(makeSuggestionButton(title))
        }
    }

    private func setupChatStack() {
        chatStackView.axis = .vertical
        chatStackView.spacing = 10
        chatStackView.translatesAutoresizingMaskIntoConstraints = false
        contentStackView.addArrangedSubview(chatStackView)
    }

    private func setupInputBar() {
        inputBar.backgroundColor = AppTheme.cardBackground
        inputBar.layer.borderWidth = 1
        inputBar.layer.borderColor = AppTheme.cardBorder.cgColor
        inputBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(inputBar)

        messageField.placeholder = "Ask about habits"
        messageField.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        messageField.textColor = AppTheme.darkGreen
        messageField.backgroundColor = AppTheme.softGreenBackground
        messageField.layer.cornerRadius = 20
        messageField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 1))
        messageField.leftViewMode = .always
        messageField.returnKeyType = .send
        messageField.delegate = self
        messageField.translatesAutoresizingMaskIntoConstraints = false

        let config = UIImage.SymbolConfiguration(pointSize: 15, weight: .bold)
        sendButton.setImage(UIImage(systemName: "arrow.up", withConfiguration: config), for: .normal)
        sendButton.tintColor = .white
        sendButton.backgroundColor = AppTheme.darkGreen
        sendButton.layer.cornerRadius = 20
        sendButton.addTarget(self, action: #selector(sendTapped), for: .touchUpInside)
        sendButton.translatesAutoresizingMaskIntoConstraints = false

        inputBar.addSubview(messageField)
        inputBar.addSubview(sendButton)

        inputBottomConstraint = inputBar.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        inputBottomConstraint?.isActive = true

        NSLayoutConstraint.activate([
            inputBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            inputBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            inputBar.heightAnchor.constraint(equalToConstant: 76),

            messageField.leadingAnchor.constraint(equalTo: inputBar.leadingAnchor, constant: 16),
            messageField.topAnchor.constraint(equalTo: inputBar.topAnchor, constant: 12),
            messageField.heightAnchor.constraint(equalToConstant: 42),

            sendButton.leadingAnchor.constraint(equalTo: messageField.trailingAnchor, constant: 10),
            sendButton.trailingAnchor.constraint(equalTo: inputBar.trailingAnchor, constant: -16),
            sendButton.centerYAnchor.constraint(equalTo: messageField.centerYAnchor),
            sendButton.widthAnchor.constraint(equalToConstant: 42),
            sendButton.heightAnchor.constraint(equalToConstant: 42)
        ])
    }

    private func observeKeyboard() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChangeFrame(_:)),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide(_:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }

    private func seedConversation() {
        appendMessage(
            ParentingAIMessage(
                role: .assistant,
                text: localSummary()
            ),
            animated: false
        )

        if let availabilityMessage = modelService.availabilityMessage {
            appendMessage(
                ParentingAIMessage(role: .assistant, text: availabilityMessage),
                animated: false
            )
        }
    }

    private var instructions: String {
        """
        You are Habit Harmony's parent coaching assistant. Use the supplied habit progress data to answer.
        Be practical, warm, brief, and specific. Focus on routines, encouragement, parent-child collaboration, and tiny next steps.
        Do not diagnose medical, developmental, or mental health conditions. When the parent asks for high-stakes advice, suggest consulting a qualified professional.
        """
    }

    private func buildPrompt(for question: String) -> String {
        """
        Habit progress snapshot:
        \(progressSnapshot())

        Parent question:
        \(question)
        """
    }

    private func progressSnapshot() -> String {
        let overview = progressManager.overview()
        let details = progressManager.habitDetails()
        let habitLines = details.prefix(12).map { detail in
            "- \(detail.habit.title): \(Int(detail.completionPercent.rounded()))% complete, \(detail.completedDays) completed, \(detail.missedDays) missed, \(detail.pendingDays) pending, best streak \(detail.bestStreak)"
        }
        let habitsText = habitLines.isEmpty ? "- No assigned habits yet" : habitLines.joined(separator: "\n")

        return """
        Active habits: \(overview.activeHabits)
        Completed days: \(overview.completedDays)/\(overview.elapsedDays)
        Missed days: \(overview.missedDays)
        Pending days: \(overview.pendingDays)
        Best streak: \(overview.bestStreak)
        Habits:
        \(habitsText)
        """
    }

    private func localSummary() -> String {
        let overview = progressManager.overview()
        guard overview.activeHabits > 0 else {
            return "No habits are assigned yet. Add one small habit first, then I can help you plan the week."
        }

        let percent = Int(overview.percent.rounded())
        if overview.missedDays > 0 {
            return "You have \(overview.activeHabits) active habits at \(percent)% consistency. I can help you turn the missed days into a smaller next step."
        }

        return "You have \(overview.activeHabits) active habits at \(percent)% consistency. Ask me what to celebrate, what to adjust, or how to keep the routine steady."
    }

    private func localFallbackResponse(for question: String) -> String {
        let overview = progressManager.overview()
        let lowercasedQuestion = question.lowercased()

        if overview.activeHabits == 0 {
            return "Start with one habit that takes under two minutes, assign it to two or three days, and celebrate the first completion. Once it is scheduled, I can read the progress here."
        }

        if lowercasedQuestion.contains("attention") || lowercasedQuestion.contains("miss") {
            let details = progressManager.habitDetails()
                .filter { $0.missedDays > 0 || $0.pendingDays > 0 || ($0.elapsedDays > 0 && $0.completionPercent < 60) }
                .prefix(3)
                .map(\.habit.title)

            if details.isEmpty {
                return "Nothing is urgent right now. Keep the routine light and reward consistency before adding more habits."
            }

            return "Focus on \(details.joined(separator: ", ")). Make the next attempt easier: shorten the task, attach it to an existing routine, and approve it quickly when done."
        }

        if lowercasedQuestion.contains("week") || lowercasedQuestion.contains("next") {
            return "For this week, keep the habit list stable, pick one reward moment, and review pending days daily. Small consistency beats adding too many new routines."
        }

        return localSummary()
    }

    private func makeSuggestionButton(_ title: String) -> UIButton {
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        configuration.baseForegroundColor = AppTheme.darkGreen
        configuration.baseBackgroundColor = AppTheme.primaryGreen.withAlphaComponent(0.14)
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8)
        configuration.cornerStyle = .capsule

        let button = UIButton(type: .system)
        button.configuration = configuration
        button.titleLabel?.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        button.titleLabel?.adjustsFontSizeToFitWidth = true
        button.titleLabel?.minimumScaleFactor = 0.78
        button.addTarget(self, action: #selector(suggestionTapped(_:)), for: .touchUpInside)
        return button
    }

    private func appendMessage(_ message: ParentingAIMessage, animated: Bool = true) {
        let row = UIView()
        row.translatesAutoresizingMaskIntoConstraints = false

        let bubble = ChatBubbleLabel()
        bubble.text = message.text
        bubble.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        bubble.numberOfLines = 0
        bubble.layer.cornerRadius = 17
        bubble.clipsToBounds = true
        bubble.translatesAutoresizingMaskIntoConstraints = false

        switch message.role {
        case .parent:
            bubble.textColor = .white
            bubble.backgroundColor = AppTheme.darkGreen
        case .assistant:
            bubble.textColor = AppTheme.darkGreen
            bubble.backgroundColor = AppTheme.softGreenBackground
        }

        row.addSubview(bubble)
        chatStackView.addArrangedSubview(row)

        var constraints = [
            bubble.topAnchor.constraint(equalTo: row.topAnchor),
            bubble.bottomAnchor.constraint(equalTo: row.bottomAnchor),
            bubble.widthAnchor.constraint(lessThanOrEqualTo: row.widthAnchor, multiplier: 0.82),
            bubble.widthAnchor.constraint(greaterThanOrEqualToConstant: 92)
        ]

        if message.role == .parent {
            constraints.append(bubble.trailingAnchor.constraint(equalTo: row.trailingAnchor))
            constraints.append(bubble.leadingAnchor.constraint(greaterThanOrEqualTo: row.leadingAnchor, constant: 42))
        } else {
            constraints.append(bubble.leadingAnchor.constraint(equalTo: row.leadingAnchor))
            constraints.append(bubble.trailingAnchor.constraint(lessThanOrEqualTo: row.trailingAnchor, constant: -42))
        }

        NSLayoutConstraint.activate(constraints)

        if animated {
            row.alpha = 0
            row.transform = CGAffineTransform(translationX: 0, y: 8)
            UIView.animate(withDuration: 0.24, delay: 0, options: [.curveEaseOut]) {
                row.alpha = 1
                row.transform = .identity
            }
        }

        view.layoutIfNeeded()
        scrollToBottom()
    }

    private func sendQuestion(_ question: String) {
        let trimmed = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isSending else { return }

        messageField.text = nil
        appendMessage(ParentingAIMessage(role: .parent, text: trimmed))
        isSending = true

        appendMessage(ParentingAIMessage(role: .assistant, text: "Thinking through the habit pattern..."))
        let thinkingRow = chatStackView.arrangedSubviews.last

        Task {
            let reply: String
            do {
                reply = try await modelService.respond(
                    to: buildPrompt(for: trimmed),
                    instructions: instructions,
                    keepsContext: true
                )
            } catch {
                reply = localFallbackResponse(for: trimmed)
            }

            if let thinkingRow {
                chatStackView.removeArrangedSubview(thinkingRow)
                thinkingRow.removeFromSuperview()
            }

            appendMessage(ParentingAIMessage(role: .assistant, text: reply))
            isSending = false
        }
    }

    private func updateSendingState() {
        sendButton.isEnabled = !isSending
        messageField.isEnabled = !isSending

        UIView.animate(withDuration: 0.2) {
            self.sendButton.alpha = self.isSending ? 0.55 : 1
        }
    }

    private func scrollToBottom() {
        DispatchQueue.main.async {
            let offsetY = max(
                -self.scrollView.adjustedContentInset.top,
                self.scrollView.contentSize.height - self.scrollView.bounds.height + self.scrollView.adjustedContentInset.bottom
            )
            self.scrollView.setContentOffset(CGPoint(x: 0, y: offsetY), animated: true)
        }
    }

    @objc private func closeTapped() {
        dismiss(animated: true)
    }

    @objc private func sendTapped() {
        sendQuestion(messageField.text ?? "")
    }

    @objc private func suggestionTapped(_ sender: UIButton) {
        sendQuestion(sender.configuration?.title ?? sender.currentTitle ?? "")
    }

    @objc private func keyboardWillChangeFrame(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let frame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
            return
        }

        let convertedFrame = view.convert(frame, from: nil)
        let overlap = max(0, view.bounds.maxY - convertedFrame.minY)
        inputBottomConstraint?.constant = -overlap
        animateKeyboardChange(notification)
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        inputBottomConstraint?.constant = 0
        animateKeyboardChange(notification)
    }

    private func animateKeyboardChange(_ notification: Notification) {
        let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? TimeInterval ?? 0.25
        let curveRaw = notification.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt ?? 0
        let options = UIView.AnimationOptions(rawValue: curveRaw << 16)

        UIView.animate(withDuration: duration, delay: 0, options: options) {
            self.view.layoutIfNeeded()
        }
    }
}

extension ParentingAIInsightsViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        sendQuestion(textField.text ?? "")
        return true
    }
}

private final class ChatBubbleLabel: UILabel {
    private let textInsets = UIEdgeInsets(top: 10, left: 13, bottom: 10, right: 13)

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: textInsets))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(
            width: size.width + textInsets.left + textInsets.right,
            height: size.height + textInsets.top + textInsets.bottom
        )
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let adjustedSize = CGSize(
            width: size.width - textInsets.left - textInsets.right,
            height: size.height - textInsets.top - textInsets.bottom
        )
        let fittingSize = super.sizeThatFits(adjustedSize)
        return CGSize(
            width: fittingSize.width + textInsets.left + textInsets.right,
            height: fittingSize.height + textInsets.top + textInsets.bottom
        )
    }
}
