//
//  TrackerCollectionViewCell.swift
//  Tracker
//
//  Created by Константин Кащеев on 22.12.2026.
//
import UIKit

protocol TrackerCollectionViewCellDelegate: AnyObject {
    func trackerCellDidTapCompleteButton(_ cell: TrackerCollectionViewCell)
}

final class TrackerCollectionViewCell: UICollectionViewCell {
    static let reuseIdentifier = "TrackerCollectionViewCell"

    weak var delegate: TrackerCollectionViewCellDelegate?

    private let cardView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 16
        view.layer.masksToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let emojiBackgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.3)
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let emojiLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .white
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let daysLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private lazy var completeButton: UIButton = {
        let button = UIButton(type: .system)
        button.layer.cornerRadius = 17
        button.clipsToBounds = true
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(completeButtonTapped), for: .touchUpInside)
        return button
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        setupConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        cardView.backgroundColor = nil
        emojiLabel.text = nil
        titleLabel.text = nil
        daysLabel.text = nil
        completeButton.setImage(nil, for: .normal)
        completeButton.backgroundColor = nil
        completeButton.isEnabled = true
        completeButton.alpha = 1.0
    }

    private func setupViews() {
        contentView.addSubview(cardView)
        cardView.addSubview(emojiBackgroundView)
        emojiBackgroundView.addSubview(emojiLabel)
        cardView.addSubview(titleLabel)

        contentView.addSubview(daysLabel)
        contentView.addSubview(completeButton)
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardView.heightAnchor.constraint(equalToConstant: 90),

            emojiBackgroundView.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 12),
            emojiBackgroundView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            emojiBackgroundView.widthAnchor.constraint(equalToConstant: 24),
            emojiBackgroundView.heightAnchor.constraint(equalToConstant: 24),

            emojiLabel.centerXAnchor.constraint(equalTo: emojiBackgroundView.centerXAnchor),
            emojiLabel.centerYAnchor.constraint(equalTo: emojiBackgroundView.centerYAnchor),

            titleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),
            titleLabel.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -12),

            completeButton.topAnchor.constraint(equalTo: cardView.bottomAnchor, constant: 8),
            completeButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            completeButton.widthAnchor.constraint(equalToConstant: 34),
            completeButton.heightAnchor.constraint(equalToConstant: 34),

            daysLabel.centerYAnchor.constraint(equalTo: completeButton.centerYAnchor),
            daysLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            daysLabel.trailingAnchor.constraint(lessThanOrEqualTo: completeButton.leadingAnchor, constant: -8)
        ])
    }

    func configure(
        with tracker: Tracker,
        isCompleted: Bool,
        completedDaysCount: Int,
        isEnabled: Bool
    ) {
        cardView.backgroundColor = tracker.color
        emojiLabel.text = tracker.emoji
        titleLabel.text = tracker.title
        daysLabel.text = daysTitle(for: completedDaysCount)

        completeButton.isEnabled = isEnabled
        completeButton.alpha = isEnabled ? 1.0 : 0.4

        let iconName = isCompleted ? "checkmark" : "plus"
        let iconConfig = UIImage.SymbolConfiguration(pointSize: 12, weight: .bold)
        completeButton.setImage(UIImage(systemName: iconName, withConfiguration: iconConfig), for: .normal)

        if isCompleted {
            completeButton.backgroundColor = tracker.color.withAlphaComponent(0.3)
            completeButton.tintColor = tracker.color
        } else {
            completeButton.backgroundColor = tracker.color
            completeButton.tintColor = .white
        }
    }
    private func daysTitle(for count: Int) -> String {
        let remainder100 = count % 100
        if (11...14).contains(remainder100) {
            return "\(count) дней"
        }

        switch count % 10 {
        case 1:
            return "\(count) день"
        case 2, 3, 4:
            return "\(count) дня"
        default:
            return "\(count) дней"
        }
    }

    private func formattedDaysText(_ count: Int) -> String {
        let mod100 = count % 100
        if (11...14).contains(mod100) {
            return "\(count) дней"
        }
        switch count % 10 {
        case 1: return "\(count) день"
        case 2, 3, 4: return "\(count) дня"
        default: return "\(count) дней"
        }
    }

    @objc private func completeButtonTapped() {
        delegate?.trackerCellDidTapCompleteButton(self)
    }
}
