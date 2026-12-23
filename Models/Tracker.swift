//
//  Tracker.swift
//  Tracker
//
//  Created by Константин Кащеев on 20.12.2026.
//
import UIKit

struct Tracker {
    let id: UUID
    let title: String
    let color: UIColor
    let emoji: String
    let schedule: Set<Weekday>
}
