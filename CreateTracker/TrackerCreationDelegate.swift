//
//  TrackerCreationDelegate.swift
//  Tracker
//
//  Created by Константин Кащеев on 22.12.2026.
//

import Foundation

protocol TrackerCreationDelegate: AnyObject {
    func trackerCreationDidCreate(
        _ tracker: Tracker,
        categoryTitle: String
    )
    func trackerCreationDidCancel()
}
