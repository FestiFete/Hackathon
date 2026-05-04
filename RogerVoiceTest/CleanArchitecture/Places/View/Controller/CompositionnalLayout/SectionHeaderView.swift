//
//  SectionHeaderView.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 13/10/2024.
//

import UIKit

@MainActor
public protocol Headerable {
    static var reuseIdentifier: String { get }
    var titleLabel: UILabel { get }
}

class SectionHeaderView: UICollectionReusableView & Headerable {
    static let reuseIdentifier = "section-header-reuse-identifier"

    var titleLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setTitle(_ title: String) {
        titleLabel.text = title
    }

    private func configure() {
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = UIFont.boldSystemFont(ofSize: 20)
        titleLabel.textColor = .black
        addSubview(titleLabel)

        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            titleLabel.topAnchor.constraint(equalTo: topAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: bottomAnchor),
            titleLabel.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
}
