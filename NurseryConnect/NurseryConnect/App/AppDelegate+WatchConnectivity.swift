//
//  AppDelegate+WatchConnectivity.swift
//  NurseryConnect
//
//  Created by Copilot.
//

import UIKit

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        _ = WatchConnectivityPhoneManager.shared
        return true
    }
}
