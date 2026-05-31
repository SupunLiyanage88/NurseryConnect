//
//  RootNavigationView.swift
//  NurseryConnect
//
//  Created by Supun Liyanage on 28/5/26.
//

import SwiftUI
import SwiftData
import UIKit

struct RootNavigationView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.modelContext) private var modelContext
    @StateObject private var dataManager = DataManager()
    @StateObject private var appState = AppState()

    var body: some View {
        Group {
            if usesSplitView {
                NavigationSplitView {
                    ChildSidebarView()
                        // Constrain sidebar width for iPad column sizing.
                        .navigationSplitViewColumnWidth(min: 200, ideal: 250, max: 300)
                } detail: {
                    detailContent
                }
            } else {
                NurseryConnectRootView()
            }
        }
        .tint(Color("PrimaryTeal"))
        .environmentObject(dataManager)
        .environmentObject(appState)
        .overlay(KeyboardShortcuts())
        .task {
            dataManager.setup(modelContext: modelContext)
            appState.refreshChildren(using: dataManager)
            WatchConnectivityPhoneManager.shared.configure(appState: appState, dataManager: dataManager)
        }
    }

    // Prefer split view on iPad while keeping iPhone on TabView.
    private var usesSplitView: Bool {
        UIDevice.current.userInterfaceIdiom == .pad || horizontalSizeClass == .regular
    }

    // Switch the primary content based on the shared tab selection.
    @ViewBuilder
    private var detailContent: some View {
        switch appState.selectedTab {
        case .home:
            NavigationStack {
                HomeScreen()
            }
        case .diary:
            NavigationStack {
                DiaryScreen()
            }
        case .incidents:
            NavigationStack {
                IncidentsListScreen()
            }
        case .reports:
            NavigationStack {
                ReportsScreen()
            }
        }
    }
}
