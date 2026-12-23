//
//  NewTrackerViewControllerDelegate.swift
//  Tracker
//
//  Created by Константин Кащеев on 22.12.2026.
//

import Foundation

protocol NewTrackerViewControllerDelegate: AnyObject {
    func newTrackerViewController(
        _ controller: NewTrackerViewController,
        didCreate tracker: Tracker,
        categoryTitle: String
    )
    func newTrackerViewControllerDidCancel(_ controller: NewTrackerViewController)
}
