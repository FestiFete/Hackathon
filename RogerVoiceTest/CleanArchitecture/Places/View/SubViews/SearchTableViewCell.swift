//
//  SearchTableViewCell.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 01/10/2024.
//

import UIKit

@MainActor
protocol SearchTableViewCellDelegate: AnyObject {
    func didSelectStar(for place: PlaceEntity)
}

class SearchTableViewCell: UITableViewCell {

    static let cellReuseIdentifier = NSStringFromClass(SearchTableViewCell.self)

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
    private weak var delegate: SearchTableViewCellDelegate?

    var place: PlaceEntity?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        // Ensure you add subviews to the contentView
        contentView.addSubview(stackView)

        // Setup constraints
        setupConstraints()

        starImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(starDidTap)))
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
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

    public func configure(isStared: Bool, place: PlaceEntity, delegate: SearchTableViewCellDelegate) {
        self.starImageView.image = UIImage(named: isStared ? "starFill" : "starLine")

        self.place = place

        self.titleLabel.textColor = .appGreen
        self.titleLabel.text = place.name

        self.delegate = delegate
    }

    @objc
    func starDidTap(_ sender: UITapGestureRecognizer) {
        guard let place else { return }
        delegate?.didSelectStar(for: place)
    }

}
