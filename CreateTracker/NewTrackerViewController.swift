//
//  NewTrackerViewController.swift
//  Tracker
//
//  Created by Константин Кащеев on 22.12.2026.
//
import UIKit

final class NewTrackerViewController: UIViewController {

    weak var creationDelegate: TrackerCreationDelegate?

    private var selectedCategoryTitle: String = "Важное"
    private var selectedSchedule: Set<Weekday> = []
    private let maxTitleLength = 38
    private var optionsTableTopConstraint: NSLayoutConstraint?

    // MARK: - UI Elements
    private let titleTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Введите название трекера"
        textField.backgroundColor = .systemGray6
        textField.layer.cornerRadius = 16
        textField.font = .systemFont(ofSize: 17)
        textField.clearButtonMode = .whileEditing
        textField.returnKeyType = .done
        textField.translatesAutoresizingMaskIntoConstraints = false

        let leftPaddingView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 1))
        textField.leftView = leftPaddingView
        textField.leftViewMode = .always
        return textField
    }()

    private let errorLabel: UILabel = {
        let label = UILabel()
        label.text = "Ограничение 38 символов"
        label.textColor = .systemRed
        label.font = .systemFont(ofSize: 13)
        label.textAlignment = .center
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private lazy var optionsTableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .systemGray6
        tableView.layer.cornerRadius = 16
        tableView.clipsToBounds = true
        tableView.isScrollEnabled = false
        tableView.separatorStyle = .none
        tableView.sectionFooterHeight = 0
        tableView.tableFooterView = UIView(frame: .zero)
        tableView.rowHeight = 75
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "OptionCell")
        return tableView
    }()

    private lazy var cancelButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Отменить", for: .normal)
        button.setTitleColor(.systemRed, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.layer.cornerRadius = 16
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.systemRed.cgColor
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(cancelButtonTapped), for: .touchUpInside)
        return button
    }()

    private lazy var createButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Создать", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.backgroundColor = .systemGray3
        button.layer.cornerRadius = 16
        button.isEnabled = false
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(createButtonTapped), for: .touchUpInside)
        return button
    }()

    private lazy var buttonsStackView: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [cancelButton, createButton])
        stack.axis = .horizontal
        stack.spacing = 8
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        setupConstraints()
        setupDismissKeyboardGesture()
        titleTextField.delegate = self
        titleTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
    }

    // MARK: - Setup
    private func setupView() {
        view.backgroundColor = .systemBackground
        title = "Новая привычка"
        navigationItem.hidesBackButton = true
        optionsTableView.tableFooterView = UIView(frame: .zero)
        view.addSubview(titleTextField)
        view.addSubview(errorLabel)
        view.addSubview(optionsTableView)
        view.addSubview(buttonsStackView)
    }

    private func setupConstraints() {
        let tableTopConstraint = optionsTableView.topAnchor.constraint(
            equalTo: titleTextField.bottomAnchor,
            constant: 24
        )
        optionsTableTopConstraint = tableTopConstraint

        NSLayoutConstraint.activate([
            titleTextField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            titleTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            titleTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            titleTextField.heightAnchor.constraint(equalToConstant: 75),

            errorLabel.topAnchor.constraint(equalTo: titleTextField.bottomAnchor, constant: 8),
            errorLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            errorLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            tableTopConstraint,
            optionsTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            optionsTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            optionsTableView.heightAnchor.constraint(equalToConstant: 150),

            buttonsStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            buttonsStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            buttonsStackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            buttonsStackView.heightAnchor.constraint(equalToConstant: 60)
        ])
    }

    private func setupDismissKeyboardGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }

    // MARK: - State & Helpers
    private func updateCreateButtonState() {
        let titleText = titleTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let isEnabled = !titleText.isEmpty && titleText.count <= maxTitleLength && !selectedSchedule.isEmpty
        createButton.isEnabled = isEnabled
        createButton.backgroundColor = isEnabled ? .label : .systemGray3
    }

    private func setTitleErrorVisible(_ isVisible: Bool) {
        errorLabel.isHidden = !isVisible
        optionsTableTopConstraint?.constant = isVisible ? 54 : 24

        UIView.animate(withDuration: 0.2) {
            self.view.layoutIfNeeded()
        }
    }

    private func scheduleDescription(for schedule: Set<Weekday>) -> String? {
        guard !schedule.isEmpty else { return nil }
        if schedule.count == Weekday.allCases.count {
            return "Каждый день"
        }

        return Weekday.allCases
            .filter { schedule.contains($0) }
            .map(\.shortTitle)
            .joined(separator: ", ")
    }


    // MARK: - Actions
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    @objc private func textFieldDidChange() {
        updateCreateButtonState()
    }

    @objc private func cancelButtonTapped() {
        creationDelegate?.trackerCreationDidCancel()
    }

    @objc private func createButtonTapped() {
        let trimmedTitle = titleTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !trimmedTitle.isEmpty,
              trimmedTitle.count <= maxTitleLength,
              !selectedSchedule.isEmpty else { return }

        let tracker = Tracker(
            id: UUID(),
            title: trimmedTitle,
            color: .systemGreen,
            emoji: "🌱",
            schedule: selectedSchedule
        )

        creationDelegate?.trackerCreationDidCreate(tracker, categoryTitle: selectedCategoryTitle)
    }
}

// MARK: - UITextFieldDelegate
extension NewTrackerViewController: UITextFieldDelegate {
    func textField(
        _ textField: UITextField,
        shouldChangeCharactersIn range: NSRange,
        replacementString string: String
    ) -> Bool {
        let currentText = textField.text ?? ""
        guard let textRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: textRange, with: string)

        if updatedText.count <= maxTitleLength {
            setTitleErrorVisible(false)
            return true
        } else {
            setTitleErrorVisible(true)
            return false
        }
    }

    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        setTitleErrorVisible(false)
        DispatchQueue.main.async { [weak self] in
            self?.updateCreateButtonState()
        }
        return true
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

// MARK: - UITableViewDataSource
extension NewTrackerViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        2
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "OptionCell", for: indexPath)
        cell.backgroundColor = .systemGray6
        cell.accessoryType = .disclosureIndicator
        cell.selectionStyle = .none
        
        // Удаляем старый кастомный разделитель при переиспользовании ячейки
        cell.contentView.subviews.filter { $0.tag == 999 }.forEach { $0.removeFromSuperview() }
        
        var content = cell.defaultContentConfiguration()
        content.textProperties.font = .systemFont(ofSize: 17)
        content.textProperties.color = .label
        
        if indexPath.row == 0 {
            content.text = "Категория"
            content.secondaryText = nil
        } else {
            content.text = "Расписание"
            content.secondaryText = scheduleDescription(for: selectedSchedule)
            content.secondaryTextProperties.font = .systemFont(ofSize: 17)
            content.secondaryTextProperties.color = .secondaryLabel
        }
        
        cell.contentConfiguration = content
        
        // Рисуем разделитель только после первой строки ("Категория")
        if indexPath.row == 0 {
            let separator = UIView()
            separator.tag = 999
            separator.backgroundColor = .separator
            separator.translatesAutoresizingMaskIntoConstraints = false
            cell.contentView.addSubview(separator)
            
            NSLayoutConstraint.activate([
                separator.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 16),
                separator.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -16),
                separator.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor),
                separator.heightAnchor.constraint(equalToConstant: 0.5)
            ])
        }
        
        return cell
    }
}
// MARK: - UITableViewDelegate
extension NewTrackerViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if indexPath.row == 1 {
            navigationItem.backBarButtonItem = UIBarButtonItem(
                title: "",
                style: .plain,
                target: nil,
                action: nil
            )

            let scheduleVC = ScheduleViewController(selectedDays: selectedSchedule)
            scheduleVC.delegate = self
            navigationController?.pushViewController(scheduleVC, animated: true)
        }
    }
}

// MARK: - ScheduleViewControllerDelegate
extension NewTrackerViewController: ScheduleViewControllerDelegate {
    func scheduleViewController(
        _ controller: ScheduleViewController,
        didSelect schedule: Set<Weekday>
    ) {
        selectedSchedule = schedule
        optionsTableView.reloadRows(at: [IndexPath(row: 1, section: 0)], with: .none)
        updateCreateButtonState()
    }
}
