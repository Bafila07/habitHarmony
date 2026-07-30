import UIKit

final class CustomHabitFormViewController: UIViewController {

    var onHabitCreated: ((HabitList) -> Void)?

    private let dataModel: HabitDataModel
    private let phases: [HabitPhase]
    private let traitOptions: [HabitTrait]
    private var formModel: CustomHabitFormModel
    private var traitButtons: [String: UIButton] = [:]

    private let scrollView = UIScrollView()
    private let contentStackView = UIStackView()
    private let nameTextField = UITextField()
    private let descriptionTextView = UITextView()
    private let phaseButton = UIButton(type: .system)
    private let traitsStackView = UIStackView()
    private let continueButton = UIButton(type: .system)

    init(dataModel: HabitDataModel = .shared) {
        self.dataModel = dataModel
        phases = dataModel.getPhases()
        traitOptions = dataModel.availableTraitOptions()
        formModel = CustomHabitFormModel(phases: phases, dataModel: dataModel)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        dataModel = .shared
        phases = dataModel.getPhases()
        traitOptions = dataModel.availableTraitOptions()
        formModel = CustomHabitFormModel(phases: phases, dataModel: dataModel)
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Custom Habit"
        view.backgroundColor = AppTheme.groupedBackground
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel,
            target: self,
            action: #selector(cancelTapped)
        )

        setupScrollView()
        setupFields()
        setupPhaseMenu()
        setupTraitRows()
        setupContinueButton()
    }

    private func setupScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.keyboardDismissMode = .interactive
        view.addSubview(scrollView)

        contentStackView.axis = .vertical
        contentStackView.spacing = 18
        contentStackView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStackView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 18),
            contentStackView.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 20),
            contentStackView.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -20),
            contentStackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -28)
        ])
    }

    private func setupFields() {
        let introLabel = UILabel()
        introLabel.text = "Create a habit that fits your child, then set its duration just like any phase habit."
        introLabel.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        introLabel.textColor = AppTheme.mutedText
        introLabel.numberOfLines = 0
        contentStackView.addArrangedSubview(introLabel)

        nameTextField.placeholder = "Habit name"
        nameTextField.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        nameTextField.clearButtonMode = .whileEditing
        nameTextField.returnKeyType = .next
        nameTextField.delegate = self
        styleInputContainer(nameTextField)

        let nameSection = makeSection(title: "Name", arrangedSubviews: [nameTextField])
        contentStackView.addArrangedSubview(nameSection)

        descriptionTextView.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        descriptionTextView.textColor = .label
        descriptionTextView.backgroundColor = .clear
        descriptionTextView.textContainerInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        descriptionTextView.layer.cornerRadius = 14
        descriptionTextView.layer.borderWidth = 1
        descriptionTextView.layer.borderColor = AppTheme.cardBorder.cgColor
        descriptionTextView.returnKeyType = .default
        descriptionTextView.delegate = self
        descriptionTextView.heightAnchor.constraint(greaterThanOrEqualToConstant: 118).isActive = true

        let descriptionSection = makeSection(title: "Description", arrangedSubviews: [descriptionTextView])
        contentStackView.addArrangedSubview(descriptionSection)
    }

    private func setupPhaseMenu() {
        phaseButton.contentHorizontalAlignment = .fill
        phaseButton.showsMenuAsPrimaryAction = true
        phaseButton.changesSelectionAsPrimaryAction = false
        phaseButton.layer.cornerRadius = 14
        phaseButton.layer.borderWidth = 1
        phaseButton.layer.borderColor = AppTheme.cardBorder.cgColor
        phaseButton.heightAnchor.constraint(equalToConstant: 54).isActive = true

        updatePhaseButton()

        let phaseSection = makeSection(title: "Phase", arrangedSubviews: [phaseButton])
        contentStackView.addArrangedSubview(phaseSection)
    }

    private func setupTraitRows() {
        traitsStackView.axis = .vertical
        traitsStackView.spacing = 10

        for trait in traitOptions {
            let button = makeTraitButton(for: trait)
            traitButtons[trait.title] = button
            traitsStackView.addArrangedSubview(button)
        }

        let traitsSection = makeSection(title: "Traits", arrangedSubviews: [traitsStackView])
        contentStackView.addArrangedSubview(traitsSection)
    }

    private func setupContinueButton() {
        let durationRow = makeDurationRow()
        contentStackView.addArrangedSubview(durationRow)

        continueButton.setTitle("Continue to Duration", for: .normal)
        continueButton.setTitleColor(.white, for: .normal)
        continueButton.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .bold)
        continueButton.backgroundColor = AppTheme.darkGreen
        continueButton.layer.cornerRadius = 18
        continueButton.heightAnchor.constraint(equalToConstant: 56).isActive = true
        continueButton.addTarget(self, action: #selector(continueTapped), for: .touchUpInside)
        contentStackView.addArrangedSubview(continueButton)
    }

    private func makeSection(title: String, arrangedSubviews: [UIView]) -> UIView {
        let card = UIView()
        card.backgroundColor = AppTheme.cardBackground
        card.layer.cornerRadius = 18
        card.layer.cornerCurve = .continuous
        card.layer.borderWidth = 1
        card.layer.borderColor = AppTheme.cardBorder.cgColor

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        titleLabel.textColor = AppTheme.darkGreen
        stack.addArrangedSubview(titleLabel)

        arrangedSubviews.forEach { stack.addArrangedSubview($0) }

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])

        return card
    }

    private func styleInputContainer(_ textField: UITextField) {
        textField.backgroundColor = .clear
        textField.borderStyle = .none
        textField.layer.cornerRadius = 14
        textField.layer.borderWidth = 1
        textField.layer.borderColor = AppTheme.cardBorder.cgColor
        textField.heightAnchor.constraint(equalToConstant: 52).isActive = true

        let leftPadding = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 1))
        textField.leftView = leftPadding
        textField.leftViewMode = .always
    }

    private func makeDurationRow() -> UIView {
        let row = UIView()
        row.backgroundColor = AppTheme.softGreenBackground
        row.layer.cornerRadius = 18
        row.layer.cornerCurve = .continuous
        row.heightAnchor.constraint(equalToConstant: 66).isActive = true

        let iconView = UIImageView(image: UIImage(systemName: "calendar.badge.clock"))
        iconView.tintColor = AppTheme.darkGreen
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = UILabel()
        titleLabel.text = "Duration"
        titleLabel.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        titleLabel.textColor = AppTheme.darkGreen
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let subtitleLabel = UILabel()
        subtitleLabel.text = "Choose dates in the next step"
        subtitleLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        subtitleLabel.textColor = AppTheme.mutedText
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false

        [iconView, titleLabel, subtitleLabel].forEach { row.addSubview($0) }

        NSLayoutConstraint.activate([
            iconView.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 16),
            iconView.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 26),
            iconView.heightAnchor.constraint(equalToConstant: 26),

            titleLabel.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 14),
            titleLabel.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -16),
            titleLabel.topAnchor.constraint(equalTo: row.topAnchor, constant: 14),

            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 3)
        ])

        return row
    }

    private func updatePhaseButton() {
        var configuration = UIButton.Configuration.plain()
        configuration.image = UIImage(systemName: formModel.selectedPhase.icon)
        configuration.imagePadding = 10
        configuration.title = formModel.selectedPhase.title
        configuration.baseForegroundColor = formModel.selectedPhase.color
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 14, bottom: 0, trailing: 14)
        phaseButton.configuration = configuration

        phaseButton.menu = UIMenu(children: phases.map { phase in
            UIAction(
                title: phase.title,
                image: UIImage(systemName: phase.icon),
                state: phase.type == formModel.selectedPhase.type ? .on : .off
            ) { [weak self] _ in
                self?.formModel.selectedPhase = phase
                self?.updatePhaseButton()
            }
        })
    }

    private func makeTraitButton(for trait: HabitTrait) -> UIButton {
        let button = UIButton(type: .system)
        button.contentHorizontalAlignment = .leading
        button.layer.cornerRadius = 14
        button.layer.borderWidth = 1
        button.layer.borderColor = AppTheme.cardBorder.cgColor
        button.heightAnchor.constraint(equalToConstant: 56).isActive = true
        button.addAction(UIAction { [weak self] _ in
            self?.toggleTrait(trait)
        }, for: .touchUpInside)
        updateTraitButton(button, trait: trait, isSelected: false)
        return button
    }

    private func toggleTrait(_ trait: HabitTrait) {
        if let index = formModel.selectedTraits.firstIndex(where: { $0.title == trait.title }) {
            formModel.selectedTraits.remove(at: index)
        } else {
            formModel.selectedTraits.append(trait)
        }

        let isSelected = formModel.selectedTraits.contains { $0.title == trait.title }
        if let button = traitButtons[trait.title] {
            updateTraitButton(button, trait: trait, isSelected: isSelected)
        }
    }

    private func updateTraitButton(_ button: UIButton, trait: HabitTrait, isSelected: Bool) {
        var configuration = UIButton.Configuration.plain()
        configuration.image = UIImage(systemName: isSelected ? "checkmark.circle.fill" : "circle")
        configuration.imagePadding = 10
        configuration.title = trait.title
        configuration.subtitle = trait.subtitle
        configuration.baseForegroundColor = isSelected ? AppTheme.darkGreen : .label
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 12, bottom: 0, trailing: 12)
        button.configuration = configuration
        button.backgroundColor = isSelected ? AppTheme.softGreenBackground : .clear
    }

    @objc private func continueTapped() {
        view.endEditing(true)
        formModel.name = nameTextField.text ?? ""
        formModel.description = descriptionTextView.text ?? ""

        do {
            let template = try formModel.validatedTemplate()
            dataModel.addCustomHabitTemplate(template)

            let completion = onHabitCreated
            dismiss(animated: true) {
                completion?(template)
            }
        } catch {
            showValidationAlert(message: error.localizedDescription)
        }
    }

    @objc private func cancelTapped() {
        dismiss(animated: true)
    }

    private func showValidationAlert(message: String) {
        let alert = UIAlertController(title: "Check Custom Habit", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension CustomHabitFormViewController: UITextFieldDelegate, UITextViewDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField === nameTextField {
            descriptionTextView.becomeFirstResponder()
        }
        return true
    }
}
