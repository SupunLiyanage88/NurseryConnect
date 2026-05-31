//
//  NurseryConnectWatchApp.swift
//  NurseryConnectWatch
//
//  Created by Supun Liyanage on 5/29/26.
//

#if os(watchOS)

import SwiftUI

@main
struct NurseryConnectWatchApp: App {
    @StateObject private var connectivityManager = WatchConnectivityManager()

    var body: some Scene {
        WindowGroup {
            WatchContentView()
                .environmentObject(connectivityManager)
        }
    }
}

#endif
