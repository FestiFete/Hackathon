//
//  UIKitHeaderView.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import UIKit
import Combine
import RogerVoiceFoundation

@MainActor
protocol UIKitHeaderViewDelegate: AnyObject {
    func textFieldDidChange(text: String)
    func textFieldDidClear()
}

class UIKitHeaderView: UIView {

    private weak var delegate: UIKitHeaderViewDelegate?

    private var cancellables = Set<AnyCancellable>()
    private var textPublisher = PassthroughSubject<String, Never>()

    lazy var textField: SearchTextField = {
        let searchIcon = UIImageView(image: UIImage(named: "search"))
        searchIcon.contentMode = .scaleAspectFit
        searchIcon.tintColor = .appGrey

        let textField = SearchTextField()
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.delegate = self
        textField.placeholder = String(localized: "Search")
        textField.autocorrectionType = .no
        textField.tintColor = .appGreen
        textField.clearButtonMode = .whileEditing
        textField.borderStyle = .roundedRect
        textField.layer.cornerRadius = 10
        textField.layer.masksToBounds = true
        textField.applyTextStyle(UIKitTypography.primaryDescription)
        textField.leftView = searchIcon
        textField.leftViewMode = .always
        textField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)

        return textField
    }()
    lazy var stackView: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [textField])
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.distribution = .fillEqually
        stack.spacing = 16
        return stack
    }()

    // MARK: - Init

    init(title: String, delegate: UIKitHeaderViewDelegate) {
        super.init(frame: .zero)

        self.delegate = delegate

        addSubview(stackView)

        setupConstraints()
        bind()
    }

    func bind() {
        textPublisher
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] _ in
                self?.delegate?.textFieldDidChange(text: self?.textField.text ?? "")
            }
            .store(in: &cancellables)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupConstraints() {
        stackView.leftAnchor.constraint(equalTo: leftAnchor, constant: 12).isActive = true
        stackView.rightAnchor.constraint(equalTo: rightAnchor, constant: -12).isActive = true
        stackView.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor).isActive = true
        stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16).isActive = true
    }

    @objc func textFieldDidChange(_ textField: UITextField) {
        textPublisher.send(textField.text ?? "")
    }
}

extension UIKitHeaderView: UITextFieldDelegate {

    func textFieldDidBeginEditing(_ textField: UITextField) {
        textField.leftView?.tintColor = .appGreen
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.leftView?.tintColor = .appGrey
        textField.resignFirstResponder()
        return true
    }

    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        delegate?.textFieldDidClear()
        return true
    }
}
