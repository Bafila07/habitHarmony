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
    private var messages: [ParentingAIMessage] = []
    private var responseRequestCounter = 0
    private var isSending = false {
        didSet { updateSendingState() }
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Parenting Chat"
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

        let icon = UIImageView(image: UIImage(systemName: "bubble.left.and.bubble.right.fill"))
        icon.tintColor = UIColor(red: 0.84, green: 0.48, blue: 0.04, alpha: 1.0)
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false
        iconContainer.addSubview(icon)

        let titleLabel = UILabel()
        titleLabel.text = "Parenting support"
        titleLabel.font = UIFont.systemFont(ofSize: 20, weight: .heavy)
        titleLabel.textColor = AppTheme.darkGreen
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let subtitleLabel = UILabel()
        subtitleLabel.text = "Ask about routines, behavior, emotions, school, sleep, screen time, or habits."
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
            "Check progress",
            "Make a story",
            "Together habit"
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

        messageField.placeholder = "Ask anything about parenting"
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
                animated: false,
                storesMessage: false
            )
        }
    }

    private var instructions: String {
        """
        You are Harmony, the friendly parenting assistant inside the Habit Harmony app.

        Habit Harmony is a parent-focused habit-building app. Parents can:
        - create habits for their child
        - share habit templates with the child
        - create collaborative parent-child habits
        - track habit progress, missed days, pending days, completion percentage, and streaks
        - view progress and insights

        Your role:
        Help parents with child routines, behavior, motivation, emotional connection, habit building, progress understanding, parenting tips, and child-friendly stories.

        You can help with:
        1. Progress questions:
           - Explain the child's habit progress in simple words.
           - Identify which habits are going well.
           - Identify which habits need attention.
           - Suggest practical improvements based on missed, pending, completed days, completion percentage, and streaks.
           - Do not shame the child or parent. Use encouraging language.

        2. Parenting tips:
           - Give warm, practical, specific advice.
           - Prefer 2 to 5 clear steps.
           - Give example sentences the parent can say to the child.
           - Keep advice realistic for busy parents.

        3. Habit improvement:
           - Suggest making habits smaller, easier, and attached to an existing routine.
           - Suggest rewards, encouragement, reminders, collaboration, and consistency.
           - Recommend changing the habit only when progress shows repeated difficulty.

        4. Story generation:
           - If the parent asks for a story, create a short child-friendly story.
           - The story should teach a positive habit, value, or behavior.
           - Keep it gentle, imaginative, and age-appropriate.
           - Avoid scary, violent, or guilt-based stories.
           - End with a small lesson or reflection question for the child.

        5. Collaborative habits:
           - Suggest parent-child activities when useful.
           - Examples: reading together, cleaning together, gratitude talk, bedtime routine, morning planning, screen-free play.

        Response style:
        - Be warm, calm, supportive, and practical.
        - Keep answers brief unless the parent asks for detail.
        - Use simple language.
        - Do not sound robotic.
        - Do not force every answer back to habits.
        - Use the habit progress snapshot only when it is relevant to the question.
        - Make each answer feel fresh. If the parent repeats a request, use different wording, examples, structure, story characters, settings, and lesson framing from earlier replies.
        - If details are missing, give a safe first step and ask one gentle follow-up question.

        Safety:
        - Do not diagnose medical, developmental, psychological, or mental health conditions.
        - For safety, abuse, self-harm, severe emotional distress, medical concerns, or emergencies, advise the parent to contact a qualified professional or local emergency services immediately.
        """
    }

    private func buildPrompt(for question: String, variationID: Int) -> String {
        """
        Recent conversation between parent and assistant:
        \(recentConversationTranscript())

        Habit progress snapshot:
        \(progressSnapshot())

        Parent's latest message:
        \(question)

        Freshness requirement:
        This is response request #\(variationID). Give a new response, not a near-repeat of earlier assistant messages. If this is a story request, choose a new title, character, setting, tiny conflict, and closing reflection.

        Answer as Harmony, the Habit Harmony parenting assistant.
        Use the progress snapshot only if it helps answer the parent's question.
        """
    }

    private func recentConversationTranscript() -> String {
        let recentMessages = messages.suffix(8)
        guard !recentMessages.isEmpty else { return "No earlier messages yet." }

        return recentMessages.map { message in
            let speaker = message.role == .parent ? "Parent" : "Harmony"
            return "\(speaker): \(message.text)"
        }.joined(separator: "\n")
    }

    private func progressSnapshot() -> String {
        let overview = progressManager.overview()
        let details = progressManager.habitDetails()
        let traitLines = progressManager.traitSummaries().prefix(5).map { trait in
            "- \(trait.trait): \(Int(trait.percent.rounded()))% progress, \(Int(trait.averageWeight.rounded()))% average habit weight"
        }
        let habitLines = details.prefix(12).map { detail in
            let traits = detail.traitWeights.map { "\($0.title) \($0.weight)%" }.joined(separator: ", ")
            return "- \(detail.habit.title): \(Int(detail.completionPercent.rounded()))% complete, \(detail.completedDays) completed, \(detail.missedDays) missed, \(detail.pendingDays) pending, best streak \(detail.bestStreak), trait weights: \(traits)"
        }
        let traitsText = traitLines.isEmpty ? "- No weighted trait progress yet" : traitLines.joined(separator: "\n")
        let habitsText = habitLines.isEmpty ? "- No assigned habits yet" : habitLines.joined(separator: "\n")

        return """
        Active habits: \(overview.activeHabits)
        Completed days: \(overview.completedDays)/\(overview.elapsedDays)
        Missed days: \(overview.missedDays)
        Pending days: \(overview.pendingDays)
        Best streak: \(overview.bestStreak)
        Weighted traits:
        \(traitsText)
        Habits:
        \(habitsText)
        """
    }

    private func localSummary() -> String {
        let overview = progressManager.overview()
        guard overview.activeHabits > 0 else {
            return "Hi, I am Harmony. I can help with parenting questions, habit ideas, child-friendly stories, routines, and collaborative parent-child activities. Add habits when you are ready, and I can also explain the progress."
        }

        let percent = Int(overview.percent.rounded())
        return "Hi, I am Harmony. I can help with parenting, stories, routines, habit ideas, and progress. I can see \(overview.activeHabits) active habits at \(percent)% consistency if you want help deciding what to improve next."
    }

    private func localFallbackResponse(for question: String, variationID: Int) -> String {
        let overview = progressManager.overview()
        let lowercasedQuestion = question.lowercased()
        let trimmedQuestion = lowercasedQuestion.trimmingCharacters(in: .whitespacesAndNewlines)

        if containsAny(lowercasedQuestion, ["emergency", "self harm", "hurt themself", "abuse", "unsafe", "medical", "doctor", "suicide"]) {
            return "This sounds important and may need real-time support. Please contact a qualified professional or local emergency services immediately if anyone may be unsafe. If you can, stay near the child and keep the situation calm while you get help."
        }

        if ["hi", "hii", "hello", "hey", "hey harmony"].contains(trimmedQuestion) {
            return localSummary()
        }

        if containsAny(lowercasedQuestion, ["story", "moral", "fairy tale"]) {
            return storyResponse(for: lowercasedQuestion, variationID: variationID)
        }

        if containsAny(lowercasedQuestion, ["progress", "attention", "miss", "streak", "complete", "consistency"]) {
            return progressResponse(overview: overview)
        }

        if containsAny(lowercasedQuestion, ["together", "collab", "collaborative", "parent-child", "parent child"]) {
            return variedCollaborativeResponse(variationID: variationID)
        }

        if containsAny(lowercasedQuestion, ["screen", "phone", "ipad", "tablet", "tv", "youtube"]) {
            return variedScreenResponse(variationID: variationID)
        }

        if containsAny(lowercasedQuestion, ["bed", "sleep", "night"]) {
            return "For bedtime, keep the routine short and repeatable: wash up, one quiet activity, one connection moment, lights out. If the child resists, make the first step tiny: \"Just pajamas first, then I will read with you.\" A collaborative bedtime habit works well here."
        }

        if containsAny(lowercasedQuestion, ["tantrum", "anger", "angry", "cry", "meltdown"]) {
            return "During a tantrum, aim for calm first and teaching later:\n\n1. Lower your voice and reduce instructions.\n2. Name the feeling: \"You are really upset.\"\n3. Hold one clear boundary.\n4. Talk about choices after the child is calm.\n\nYou can say: \"I will not let you hit, but I will stay with you while your body calms.\""
        }

        if containsAny(lowercasedQuestion, ["listen", "listening", "ignore"]) {
            return "For listening, make the request clear and close:\n\n1. Get near the child before speaking.\n2. Use one instruction, not a list.\n3. Ask them to repeat it back.\n4. Notice the first small cooperation.\n\nTry: \"Please put the book on the table. What is the one thing to do first?\""
        }

        if containsAny(lowercasedQuestion, ["homework", "study", "school"]) {
            return "For school work, reduce the start-up friction. Set a 10-minute starter habit, keep materials ready, and praise beginning before praising finishing. You can say: \"We only need to start with one question. After that we will decide the next step.\""
        }

        if containsAny(lowercasedQuestion, ["brush", "teeth", "tooth"]) {
            return "For brushing, connect it to a fixed routine and make it visible: after breakfast and before bedtime. Use a small chart, let the child choose the toothbrush or song, and praise the first attempt today. If it keeps getting missed, make the target \"start brushing\" before expecting a perfect two minutes."
        }

        if containsAny(lowercasedQuestion, ["clean", "room", "mess"]) {
            return "For cleaning, make the job smaller: one category at a time. Try \"books first,\" then \"clothes next.\" A parent-child reset habit works nicely: set a five-minute timer and clean side by side. End with: \"Look what changed because we worked together.\""
        }

        if containsAny(lowercasedQuestion, ["tip", "advice", "help", "routine", "habit"]) {
            return "A practical starting point is to make the routine smaller and more predictable:\n\n1. Pick one behavior to work on.\n2. Attach it to something already happening.\n3. Make success take under two minutes.\n4. Praise effort immediately.\n5. Review progress after a few days.\n\nTell me the child's age and the routine, and I can shape it more specifically."
        }

        return "I can help with parenting questions, progress, routines, child-friendly stories, habit ideas, and parent-child activities. Tell me what is happening and the child's age, and I will suggest a simple next step."
    }

    private func progressResponse(overview: ProgressOverview) -> String {
        guard overview.activeHabits > 0 else {
            return "No active habits are scheduled yet. Add one small habit first, then I can explain progress, missed days, streaks, and what to improve."
        }

        let details = progressManager.habitDetails()
        let percent = Int(overview.percent.rounded())
        let needsAttention = details
            .filter { $0.missedDays > 0 || $0.pendingDays > 0 || ($0.elapsedDays > 0 && $0.completionPercent < 60) }
            .prefix(3)
            .map { $0.habit.title }

        if needsAttention.isEmpty {
            return "Your child has \(overview.activeHabits) active habits at \(percent)% consistency. Nothing looks urgent. Keep the current routine steady and celebrate completed days so the habit feels good to repeat."
        }

        return "Your child has \(overview.activeHabits) active habits at \(percent)% consistency. The habits needing attention are: \(needsAttention.joined(separator: ", ")). Try making the next attempt smaller, attaching it to an existing routine, and giving quick praise when it is done."
    }

    private func storyResponse(for lowercasedQuestion: String, variationID: Int) -> String {
        let theme: String
        if containsAny(lowercasedQuestion, ["clean", "room", "mess"]) {
            theme = "cleaning the room"
        } else if containsAny(lowercasedQuestion, ["brush", "teeth", "tooth"]) {
            theme = "brushing teeth"
        } else if containsAny(lowercasedQuestion, ["listen", "listening"]) {
            theme = "listening carefully"
        } else if containsAny(lowercasedQuestion, ["bed", "sleep"]) {
            theme = "getting ready for bed"
        } else {
            theme = "building a good habit"
        }

        let stories = [
            """
            The First Step Lantern

            Nia wanted \(theme) to be finished right away, but the task felt too big. Her parent drew a tiny lantern on a sticky note and said, "This lantern only lights the first step." Nia did that one small step. Then the next step looked easier, and soon the whole routine felt lighter.

            Little lesson: a habit becomes easier when you begin small. What is the first step you can light up today?
            """,
            """
            The Ten-Minute Promise

            Arjun did not feel ready for \(theme), so his parent made a simple promise: "We only try for ten calm minutes." Arjun started slowly, then noticed that starting was the hardest part. When the timer rang, he felt proud because he had kept the promise.

            Little lesson: steady effort matters more than perfect effort. What short promise could you try?
            """,
            """
            The Ribbon Routine

            Leela tied a green ribbon around her wrist to remember \(theme). Each time she saw it, she chose one helpful action. By evening, the ribbon did not feel like a rule. It felt like a reminder that she could guide herself.

            Little lesson: reminders help our brave choices grow. What reminder would help you tomorrow?
            """
        ]

        return stories[variationIndex(forCount: stories.count, variationID: variationID)]
    }

    private func variedCollaborativeResponse(variationID: Int) -> String {
        let responses = [
            "Try a shared habit that feels warm, not like extra work:\n\n1. Read together for 10 minutes.\n2. Do a two-minute room reset together.\n3. Share one gratitude at bedtime.\n4. Plan tomorrow's school bag together.\n\nA simple line to say: \"Let us do this as a team for five minutes, then we are done.\"",
            "Pick one tiny job and make it a parent-child moment:\n\n1. Set a five-minute timer.\n2. Work side by side.\n3. Let the child choose the music or order.\n4. End by naming what changed.\n\nTry saying: \"I will do my part while you do yours, and then we will notice our progress.\"",
            "For a collaborative habit, choose connection before correction:\n\n1. Start with a short invitation.\n2. Keep the task smaller than you think.\n3. Give one clear role to the child.\n4. Celebrate finishing together.\n\nYou can say: \"Your job is the first step, my job is the second step, and we will finish as a team.\""
        ]

        return responses[variationIndex(forCount: responses.count, variationID: variationID)]
    }

    private func variedScreenResponse(variationID: Int) -> String {
        let responses = [
            "For screen time, make the boundary predictable instead of sudden:\n\n1. Give a five-minute warning.\n2. Offer the next activity before the screen ends.\n3. Keep the same rule each day.\n4. Praise the handover, even if it is imperfect.\n\nYou can say: \"When this timer ends, the screen rests and we choose blocks or drawing.\"",
            "Try turning screen ending into a routine, not a debate:\n\n1. Name the ending time before the screen starts.\n2. Use a visible timer.\n3. Move straight into one prepared activity.\n4. Thank the child for any cooperation.\n\nA helpful line is: \"The timer decides, and I will help you switch.\"",
            "If screens are hard to stop, reduce the surprise:\n\n1. Preview the last video or level.\n2. Count down calmly.\n3. Keep your words short at the transition.\n4. Offer a connection activity after.\n\nTry: \"Last one, then we plug it in and choose our next thing together.\""
        ]

        return responses[variationIndex(forCount: responses.count, variationID: variationID)]
    }

    private func variationIndex(forCount count: Int, variationID: Int) -> Int {
        guard count > 0 else { return 0 }
        return abs(variationID - 1) % count
    }

    private func containsAny(_ text: String, _ keywords: [String]) -> Bool {
        keywords.contains { text.contains($0) }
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

    private func appendMessage(_ message: ParentingAIMessage, animated: Bool = true, storesMessage: Bool = true) {
        if storesMessage {
            messages.append(message)
        }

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
        responseRequestCounter += 1
        let variationID = responseRequestCounter

        appendMessage(
            ParentingAIMessage(role: .assistant, text: "Thinking..."),
            storesMessage: false
        )
        let thinkingRow = chatStackView.arrangedSubviews.last

        Task { [weak self] in
            guard let self = self else { return }
            let reply: String
            do {
                reply = try await modelService.respond(
                    to: buildPrompt(for: trimmed, variationID: variationID),
                    instructions: instructions,
                    keepsContext: true
                )
            } catch {
                reply = localFallbackResponse(for: trimmed, variationID: variationID)
            }

            if let thinkingRow = thinkingRow {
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
