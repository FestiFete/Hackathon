//
//  TableViewCustomDataSource.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import UIKit

public class TableViewDataSource<T: Codable>: NSObject, UITableViewDataSource {

    public typealias CellConfigurator = (T, UITableViewCell)-> Void
    public typealias CellHeight = (IndexPath)-> CGFloat
    private(set) var models: [T]
    private let reuseIdentifier:String
    public var cellConfigurator: CellConfigurator?

    public init(models: [T] = [], reuseIdentifier: String) {
        self.models = models
        self.reuseIdentifier = reuseIdentifier
    }

    public func updateModels(models: [T]) {
        self.models = models
    }

    public func model(atIndex index: Int) -> T {
        return models[index]
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return models.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let model = models[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: reuseIdentifier, for: indexPath)
        cellConfigurator?(model, cell)
        return cell
    }
}


