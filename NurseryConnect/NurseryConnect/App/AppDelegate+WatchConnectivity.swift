//
//  AppDelegate+WatchConnectivity.swift
//  NurseryConnect
//
//  Created by Supun Liyanage on 5/29/26.
//

import UIKit

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        _ = WatchConnectivityPhoneManager.shared
        return true
    }
}
