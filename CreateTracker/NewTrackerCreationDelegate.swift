//
//  NewTrackerCreationDelegate.swift
//  Tracker
//
//  Created by Константин Кащеев on 22.12.2026.
//
import Foundation

protocol NewTrackerCreationDelegate: AnyObject {
    func didFinishCreatingTracker(draft: NewTrackerDraft)
}
