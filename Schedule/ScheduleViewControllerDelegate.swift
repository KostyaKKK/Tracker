//
//  ScheduleViewControllerDelegate.swift
//  Tracker
//
//  Created by Константин Кащеев on 22.12.2026.
//
import Foundation

protocol ScheduleViewControllerDelegate: AnyObject {
    func scheduleViewController(
        _ controller: ScheduleViewController,
        didSelect schedule: Set<WeekDay>
    )
}
