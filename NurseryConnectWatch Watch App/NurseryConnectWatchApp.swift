//
//  NurseryConnectWatchApp.swift
//  NurseryConnectWatch
//
//  Created by Copilot.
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
