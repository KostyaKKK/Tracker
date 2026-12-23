//
//  SceneDelegate.swift
//  Tracker
//
//  Created by Константин Кащеев on 07.12.2026.
//
import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

//MARK: - Properties
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        
//MARK: - Scene Lifestyle
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = TabBarController()
        self.window = window
        window.makeKeyAndVisible()
    }
}
