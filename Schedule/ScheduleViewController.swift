//
//  ScheduleViewController.swift
//  Tracker
//
//  Created by Константин Кащеев on 22.12.2026.
//
import UIKit

final class ScheduleViewController: UIViewController {

    weak var delegate: ScheduleViewControllerDelegate?

    private var selectedDays: Set<Weekday>

    // MARK: - Constants
    private enum Layout {
        static let separatorTag = 999
        static let rowHeight: CGFloat = 75
        static let horizontalInset: CGFloat = 16
        static let separatorHeight: CGFloat = 0.5
    }

    // MARK: - UI Elements
    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .systemGray6
        tableView.layer.cornerRadius = 16
        tableView.clipsToBounds = true
        tableView.isScrollEnabled = false
        tableView.rowHeight = Layout.rowHeight
        tableView.separatorStyle = .none
        tableView.sectionHeaderTopPadding = 0
        tableView.sectionHeaderHeight = 0
        tableView.sectionFooterHeight = 0
        tableView.tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: 0, height: CGFloat.leastNormalMagnitude))
        tableView.tableFooterView = UIView(frame: .zero)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "ScheduleCell")
        return tableView
    }()

    private lazy var doneButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Готово", for: .normal)
        button.setTitleColor(.systemBackground, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.backgroundColor = .label
        button.layer.cornerRadius = 16
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(doneButtonTapped), for: .touchUpInside)
        return button
    }()

    // MARK: - Init
    init(selectedDays: Set<Weekday>) {
        self.selectedDays = selectedDays
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        setupConstraints()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        hideBackButton()
    }

    // MARK: - Setup
    private func setupView() {
        view.backgroundColor = .systemBackground
        title = "Расписание"
        hideBackButton()

        view.addSubview(tableView)
        view.addSubview(doneButton)
    }

    private func hideBackButton() {
        navigationItem.hidesBackButton = true
        navigationItem.setHidesBackButton(true, animated: false)
        navigationItem.leftBarButtonItem = nil
    }

    private func setupConstraints() {
        let tableHeight = CGFloat(Weekday.allCases.count) * Layout.rowHeight

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            tableView.heightAnchor.constraint(equalToConstant: tableHeight),

            doneButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            doneButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            doneButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            doneButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }

    // MARK: - Actions
    @objc private func switchValueChanged(_ sender: UISwitch) {
        let days = Weekday.allCases
        let dayIndex = sender.tag
        guard days.indices.contains(dayIndex) else { return }
        let day = days[dayIndex]

        if sender.isOn {
            selectedDays.insert(day)
        } else {
            selectedDays.remove(day)
        }
    }

    @objc private func doneButtonTapped() {
        delegate?.scheduleViewController(self, didSelect: selectedDays)
        navigationController?.popViewController(animated: true)
    }
}

// MARK: - UITableViewDataSource
extension ScheduleViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        Weekday.allCases.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ScheduleCell", for: indexPath)
        let days = Weekday.allCases
        let day = days[indexPath.row]

        cell.backgroundColor = .systemGray6
        cell.selectionStyle = .none
        cell.contentView.subviews
            .filter { $0.tag == Layout.separatorTag }
            .forEach { $0.removeFromSuperview() }

        var content = cell.defaultContentConfiguration()
        content.text = day.fullTitle
        content.textProperties.font = .systemFont(ofSize: 17)
        content.textProperties.color = .label
        cell.contentConfiguration = content

        let toggle = UISwitch()
        toggle.tag = indexPath.row
        toggle.onTintColor = .systemBlue
        toggle.isOn = selectedDays.contains(day)
        toggle.addTarget(self, action: #selector(switchValueChanged(_:)), for: .valueChanged)
        cell.accessoryView = toggle

        if indexPath.row < days.count - 1 {
            let separator = UIView()
            separator.tag = Layout.separatorTag
            separator.backgroundColor = .separator
            separator.translatesAutoresizingMaskIntoConstraints = false
            cell.contentView.addSubview(separator)

            NSLayoutConstraint.activate([
                separator.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: Layout.horizontalInset),
                separator.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -Layout.horizontalInset),
                separator.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor),
                separator.heightAnchor.constraint(equalToConstant: Layout.separatorHeight)
            ])
        }

        return cell
    }
}

// MARK: - UITableViewDelegate
extension ScheduleViewController: UITableViewDelegate {}
