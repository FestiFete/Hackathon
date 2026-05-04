//
//  SearchCollectionViewCell.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 13/10/2024.
//

import UIKit

@MainActor
protocol SearchCollectionViewCellDelegate: AnyObject {
    func didSelectStar(for place: PlaceEntity)
}

struct SearchCollectionViewCellContentConfiguration: UIContentConfiguration {
    var place: PlaceEntity
    var isStared: Bool
    var delegate: SearchCollectionViewCellDelegate

    func makeContentView() -> UIView & UIContentView {
        return SearchCollectionViewCell(configuration: self, delegate: delegate)
    }

    func updated(for state: UIConfigurationState) -> SearchCollectionViewCellContentConfiguration {
        // Update configuration for different states (e.g., selected or highlighted)
        // You can check for different states like:
        // let isSelected = (state as? UICellConfigurationState)?.isSelected ?? false
        return self
    }
}

class SearchCollectionViewCell: UICollectionViewCell, UIContentView {

    static let reuseIdentifier = NSStringFromClass(SearchCollectionViewCell.self)

    private lazy var starImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.isUserInteractionEnabled = true
        return imageView
    }()
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.backgroundColor = UIColor(.clear)
        label.applyTextStyle(UIKitTypography.primaryDescription)
        return label
    }()
    private lazy var stackView: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [starImageView, titleLabel])
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .horizontal
        stack.alignment = .center
        stack.distribution = .fill
        stack.spacing = 12
        return stack
    }()
    private weak var delegate: SearchCollectionViewCellDelegate?

    var place: PlaceEntity?

    private var currentConfiguration: SearchCollectionViewCellContentConfiguration!

    var configuration: UIContentConfiguration {
        get { currentConfiguration }
        set {
            // Ensure the new configuration is of the correct type
            guard let newConfig = newValue as? SearchCollectionViewCellContentConfiguration else { return }
            apply(configuration: newConfig)
        }
    }

    init(configuration: SearchCollectionViewCellContentConfiguration, delegate: SearchCollectionViewCellDelegate
    ) {
        super.init(frame: .zero)

        self.delegate = delegate
        setupViews()
        apply(configuration: configuration)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupViews() {
        // Ensure you add subviews to the contentView
        contentView.addSubview(stackView)

        // Setup constraints
        setupConstraints()

        starImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(starDidTap)))
    }

    private func apply(configuration: SearchCollectionViewCellContentConfiguration) {
        currentConfiguration = configuration
        place = configuration.place
        titleLabel.text = configuration.place.name
        starImageView.image = UIImage(named: configuration.isStared ? "starFill" : "starLine")
    }

    private func setupConstraints() {
        starImageView.heightAnchor.constraint(equalToConstant: 24).isActive = true
        starImageView.widthAnchor.constraint(equalToConstant: 24).isActive = true

        titleLabel.heightAnchor.constraint(equalToConstant: 60).isActive = true

        stackView.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 10).isActive = true
        stackView.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -10).isActive = true
        stackView.topAnchor.constraint(equalTo: contentView.topAnchor).isActive = true
        stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor).isActive = true
    }

    @objc
    func starDidTap(_ sender: UITapGestureRecognizer) {
        guard let place else { return }
        delegate?.didSelectStar(for: place)
    }

}
