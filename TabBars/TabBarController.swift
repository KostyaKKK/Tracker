//
//  TabBarController.swift
//  Tracker
//
//  Created by Константин Кащеев on 07.12.2026.
//
import UIKit

final class TabBarController: UITabBarController {

// MARK: - Lifecycle
override func viewDidLoad() {
        super.viewDidLoad()
        setupTabBar()
        setupViewControllers()
    }
// MARK: - Setup
    private func setupTabBar() {
        let activeBlue = UIColor(hex: 0x3772E7)
        let inactiveGray = UIColor(hex: 0xAEAFB4)
        tabBar.tintColor = activeBlue
        tabBar.unselectedItemTintColor = inactiveGray
        
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .systemBackground
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
    }
    
private func setupViewControllers() {
    let trackersViewController = TrackersViewController()
    let trackersNavigationController = UINavigationController(rootViewController: trackersViewController)
    trackersNavigationController.navigationBar.prefersLargeTitles = true
    trackersNavigationController.tabBarItem = UITabBarItem(
                title: "Трекеры",
                image: UIImage(systemName: "record.circle.fill"),
                selectedImage: UIImage(systemName: "record.circle.fill")
            )
    let statisticsViewController = StatisticsViewController()
            statisticsViewController.tabBarItem = UITabBarItem(
                title: "Статистика",
                image: UIImage(systemName: "hare.fill"),
                selectedImage: UIImage(systemName: "hare.fill")
            )
    viewControllers = [trackersNavigationController, statisticsViewController]
    }
    
}
