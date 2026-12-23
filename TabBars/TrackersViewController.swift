//
//  TrackersViewController.swift
//  Tracker
//
//  Created by Константин Кащеев on 07.12.2026.
//
import UIKit

final class TrackersViewController: UIViewController {

    // MARK: - Models
    private var categories: [TrackerCategory] = []
    private var completedTrackers: [TrackerRecord] = []
    private var currentDate: Date = Date()
    private var visibleCategories: [TrackerCategory] = []
    private var searchText: String = ""

    // MARK: - Formatters
    private lazy var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "dd.MM.yy"
        return formatter
    }()

    // MARK: - UI Elements
    private lazy var searchTextField: UISearchTextField = {
        let searchField = UISearchTextField()
        searchField.placeholder = "Поиск"
        searchField.backgroundColor = .systemGray6
        searchField.translatesAutoresizingMaskIntoConstraints = false
        searchField.addTarget(self, action: #selector(searchTextChanged), for: .editingChanged)
        return searchField
    }()

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .systemBackground
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.dataSource = self
        collectionView.delegate = self
        return collectionView
    }()

    private let emptyStateImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "EmptyTrackersStar") ?? UIImage(systemName: "sparkles")
        imageView.tintColor = .systemGray3
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = "Что будем отслеживать?"
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .label
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private lazy var dateButton: UIButton = {
        var configuration = UIButton.Configuration.filled()
        configuration.title = dateFormatter.string(from: currentDate)
        configuration.baseForegroundColor = .label
        configuration.baseBackgroundColor = .systemGray6
        configuration.cornerStyle = .medium
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12)
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = .systemFont(ofSize: 17, weight: .regular)
            return outgoing
        }

        let button = UIButton(configuration: configuration)
        button.addTarget(self, action: #selector(dateButtonTapped), for: .touchUpInside)
        return button
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        registerCollectionViewItems()
        setupNavigationBar()
        setupConstraints()
        reloadVisibleCategories()
    }

    // MARK: - Setup
    private func setupView() {
        view.backgroundColor = .systemBackground
        view.addSubview(searchTextField)
        view.addSubview(collectionView)
        view.addSubview(emptyStateImageView)
        view.addSubview(emptyStateLabel)
    }

    private func registerCollectionViewItems() {
        collectionView.register(
            TrackerCollectionViewCell.self,
            forCellWithReuseIdentifier: TrackerCollectionViewCell.reuseIdentifier
        )
        collectionView.register(
            TrackerCategoryHeaderView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: TrackerCategoryHeaderView.reuseIdentifier
        )
    }

    private func setupNavigationBar() {
        title = "Трекеры"
        navigationItem.largeTitleDisplayMode = .always

        let addButton = UIBarButtonItem(
            image: UIImage(systemName: "plus"),
            style: .plain,
            target: self,
            action: #selector(addButtonTapped)
        )
        addButton.tintColor = .label
        navigationItem.leftBarButtonItem = addButton

        let dateBarButton = UIBarButtonItem(customView: dateButton)
        if #available(iOS 26.0, *) {
            dateBarButton.hidesSharedBackground = true
            addButton.hidesSharedBackground = true
        }
        navigationItem.rightBarButtonItem = dateBarButton
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            searchTextField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            searchTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            searchTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            searchTextField.heightAnchor.constraint(equalToConstant: 36),

            collectionView.topAnchor.constraint(equalTo: searchTextField.bottomAnchor, constant: 16),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            emptyStateImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateImageView.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor, constant: 20),
            emptyStateImageView.widthAnchor.constraint(equalToConstant: 80),
            emptyStateImageView.heightAnchor.constraint(equalToConstant: 80),

            emptyStateLabel.topAnchor.constraint(equalTo: emptyStateImageView.bottomAnchor, constant: 8),
            emptyStateLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            emptyStateLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
    }

    // MARK: - State & Data Mutations
    func addTracker(_ tracker: Tracker, toCategoryTitle categoryTitle: String) {
        let updatedCategories: [TrackerCategory]

        if let index = categories.firstIndex(where: { $0.title == categoryTitle }) {
            let existingCategory = categories[index]
            let updatedTrackers = existingCategory.trackers + [tracker]
            let updatedCategory = TrackerCategory(
                title: existingCategory.title,
                trackers: updatedTrackers
            )
            updatedCategories = categories.enumerated().map { idx, category in
                idx == index ? updatedCategory : category
            }
        } else {
            let newCategory = TrackerCategory(title: categoryTitle, trackers: [tracker])
            updatedCategories = categories + [newCategory]
        }

        categories = updatedCategories
        reloadVisibleCategories()
    }

    func toggleTrackerCompletion(trackerID: UUID, on date: Date) {
        guard !isFutureDate(date) else { return }

        let normalizedDate = startOfDay(date)

        if let existingIndex = completedTrackers.firstIndex(where: {
            $0.trackerID == trackerID && isSameDay($0.date, normalizedDate)
        }) {
            var updatedRecords = completedTrackers
            updatedRecords.remove(at: existingIndex)
            completedTrackers = updatedRecords
        } else {
            let newRecord = TrackerRecord(trackerID: trackerID, date: normalizedDate)
            completedTrackers = completedTrackers + [newRecord]
        }

        reloadVisibleCategories()
    }

    func isTrackerCompleted(trackerID: UUID, on date: Date) -> Bool {
        let normalizedDate = startOfDay(date)
        return completedTrackers.contains {
            $0.trackerID == trackerID && isSameDay($0.date, normalizedDate)
        }
    }

    func completedDaysCount(for trackerID: UUID) -> Int {
        completedTrackers.filter { $0.trackerID == trackerID }.count
    }

    // MARK: - Filtering & Empty State
    private func reloadVisibleCategories() {
        let calendar = Calendar.current
        let weekdayRaw = calendar.component(.weekday, from: currentDate)
        let currentWeekday = Weekday(rawValue: weekdayRaw)
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        visibleCategories = categories.compactMap { category in
            let filteredTrackers = category.trackers.filter { tracker in
                let matchesSchedule: Bool
                if tracker.schedule.isEmpty {
                    let isCompletedEver = completedTrackers.contains { $0.trackerID == tracker.id }
                    matchesSchedule = !isCompletedEver
                } else if let currentWeekday {
                    matchesSchedule = tracker.schedule.contains(currentWeekday)
                } else {
                    matchesSchedule = false
                }

                let matchesSearch = query.isEmpty ||
                    tracker.title.localizedCaseInsensitiveContains(query)

                return matchesSchedule && matchesSearch
            }

            guard !filteredTrackers.isEmpty else { return nil }
            return TrackerCategory(title: category.title, trackers: filteredTrackers)
        }

        updateEmptyState(hasSearchQuery: !query.isEmpty)
        collectionView.reloadData()
    }

    private func updateEmptyState(hasSearchQuery: Bool) {
        let isEmpty = visibleCategories.isEmpty
        emptyStateImageView.isHidden = !isEmpty
        emptyStateLabel.isHidden = !isEmpty
        collectionView.isHidden = isEmpty
        emptyStateLabel.text = hasSearchQuery ? "Ничего не найдено" : "Что будем отслеживать?"
    }

    // MARK: - Date Helpers
    private func startOfDay(_ date: Date, calendar: Calendar = .current) -> Date {
        calendar.startOfDay(for: date)
    }

    private func isSameDay(_ lhs: Date, _ rhs: Date, calendar: Calendar = .current) -> Bool {
        calendar.isDate(lhs, inSameDayAs: rhs)
    }

    private func isFutureDate(_ date: Date, calendar: Calendar = .current) -> Bool {
        startOfDay(date, calendar: calendar) > startOfDay(Date(), calendar: calendar)
    }

    // MARK: - Actions
    @objc private func addButtonTapped() {
        let typeSelectionVC = TrackerTypeSelectionViewController()
        typeSelectionVC.creationDelegate = self
        let navigationController = UINavigationController(rootViewController: typeSelectionVC)
        present(navigationController, animated: true)
    }

    @objc private func searchTextChanged() {
        searchText = searchTextField.text ?? ""
        reloadVisibleCategories()
    }

    @objc private func dateButtonTapped() {
        let pickerVC = UIViewController()
        pickerVC.modalPresentationStyle = .popover

        let picker = UIDatePicker()
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .inline
        picker.locale = Locale(identifier: "ru_RU")
        picker.date = currentDate
        picker.translatesAutoresizingMaskIntoConstraints = false
        picker.addTarget(self, action: #selector(modalDatePickerChanged(_:)), for: .valueChanged)

        pickerVC.view.addSubview(picker)
        NSLayoutConstraint.activate([
            picker.topAnchor.constraint(equalTo: pickerVC.view.topAnchor, constant: 8),
            picker.leadingAnchor.constraint(equalTo: pickerVC.view.leadingAnchor, constant: 8),
            picker.trailingAnchor.constraint(equalTo: pickerVC.view.trailingAnchor, constant: -8),
            picker.bottomAnchor.constraint(equalTo: pickerVC.view.bottomAnchor, constant: -8)
        ])

        pickerVC.preferredContentSize = CGSize(width: 340, height: 340)
        if let popover = pickerVC.popoverPresentationController {
            popover.sourceView = dateButton
            popover.sourceRect = dateButton.bounds
            popover.permittedArrowDirections = .up
            popover.delegate = self
        }

        present(pickerVC, animated: true)
    }

    @objc private func modalDatePickerChanged(_ sender: UIDatePicker) {
        currentDate = sender.date
        dateButton.configuration?.title = dateFormatter.string(from: currentDate)
        reloadVisibleCategories()
    }
}

// MARK: - UIPopoverPresentationControllerDelegate
extension TrackersViewController: UIPopoverPresentationControllerDelegate {
    func adaptivePresentationStyle(
        for controller: UIPresentationController
    ) -> UIModalPresentationStyle {
        .none
    }
}

// MARK: - UICollectionViewDataSource
extension TrackersViewController: UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        visibleCategories.count
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        visibleCategories[section].trackers.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: TrackerCollectionViewCell.reuseIdentifier,
            for: indexPath
        ) as? TrackerCollectionViewCell else {
            return UICollectionViewCell()
        }

        let tracker = visibleCategories[indexPath.section].trackers[indexPath.item]
        let isCompleted = isTrackerCompleted(trackerID: tracker.id, on: currentDate)
        let daysCount = completedDaysCount(for: tracker.id)
        let canComplete = !isFutureDate(currentDate)

        cell.delegate = self
        cell.configure(
            with: tracker,
            isCompleted: isCompleted,
            completedDaysCount: daysCount,
            isEnabled: canComplete
        )
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader,
              let header = collectionView.dequeueReusableSupplementaryView(
                  ofKind: kind,
                  withReuseIdentifier: TrackerCategoryHeaderView.reuseIdentifier,
                  for: indexPath
              ) as? TrackerCategoryHeaderView else {
            return UICollectionReusableView()
        }

        header.configure(title: visibleCategories[indexPath.section].title)
        return header
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension TrackersViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let availableWidth = collectionView.bounds.width - 32 - 9
        let itemWidth = floor(availableWidth / 2)
        return CGSize(width: itemWidth, height: 148)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        insetForSectionAt section: Int
    ) -> UIEdgeInsets {
        UIEdgeInsets(top: 12, left: 16, bottom: 16, right: 16)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        referenceSizeForHeaderInSection section: Int
    ) -> CGSize {
        CGSize(width: collectionView.bounds.width, height: 34)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumInteritemSpacingForSectionAt section: Int
    ) -> CGFloat {
        9
    }
}

// MARK: - TrackerCollectionViewCellDelegate
extension TrackersViewController: TrackerCollectionViewCellDelegate {
    func trackerCellDidTapCompleteButton(_ cell: TrackerCollectionViewCell) {
        guard let indexPath = collectionView.indexPath(for: cell) else { return }
        let tracker = visibleCategories[indexPath.section].trackers[indexPath.item]
        toggleTrackerCompletion(trackerID: tracker.id, on: currentDate)
    }
}

// MARK: - TrackerCreationDelegate
extension TrackersViewController: TrackerCreationDelegate {
    func trackerCreationDidCreate(_ tracker: Tracker, categoryTitle: String) {
        addTracker(tracker, toCategoryTitle: categoryTitle)
        dismiss(animated: true)
    }

    func trackerCreationDidCancel() {
        dismiss(animated: true)
    }
}
