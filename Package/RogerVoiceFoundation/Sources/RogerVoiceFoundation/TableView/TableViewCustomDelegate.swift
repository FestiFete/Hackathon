//
//  TableViewCustomDelegate.swift
//  RogerVoiceTest
//
//  Created by Guillaume Mirambeau on 30/09/2024.
//

import UIKit

public class TableViewDelegate<T: Codable>: NSObject, UITableViewDelegate {
    private let dataSource: TableViewDataSource<T>
    private let itemSelector: TypedClosure<T>?

    public init(dataSource: TableViewDataSource<T>, itemSelector: TypedClosure<T>?) {
        self.dataSource = dataSource
        self.itemSelector = itemSelector
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        itemSelector?(dataSource.models[indexPath.row])
        tableView.deselectRow(at: indexPath, animated: true)
    }
}
