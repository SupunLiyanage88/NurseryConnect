//
//  NurseryConnectApp.swift
//  NurseryConnect
//
//  Created by Supun Liyanage on 4/3/26.
//

import SwiftUI
import SwiftData

@main
struct NurseryConnectApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var reportWindowState = ReportWindowState()

    var body: some Scene {
        WindowGroup {
            RootNavigationView()
                .environmentObject(reportWindowState)
        }
        .modelContainer(for: [Child.self, DiaryEntry.self, Incident.self])

        WindowGroup(id: "report") {
            NavigationStack {
                ReportWindowView()
                    .environmentObject(reportWindowState)
            }
        }
        .modelContainer(for: [Child.self, DiaryEntry.self, Incident.self])
    }
}
