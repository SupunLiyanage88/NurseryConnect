//
//  NurseryConnectRootView.swift
//  NurseryConnect
//
//  Created by Supun Liyanage on 4/3/26.
//

import SwiftUI
struct NurseryConnectRootView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        TabView(selection: $appState.selectedTab) {
            NavigationStack {
                HomeScreen()
            }
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            .tag(AppTab.home)

            NavigationStack {
                DiaryScreen()
            }
            .tabItem {
                Label("Diary", systemImage: "book.pages.fill")
            }
            .tag(AppTab.diary)

            NavigationStack {
                IncidentsListScreen()
            }
            .tabItem {
                Label("Incidents", systemImage: "exclamationmark.shield.fill")
            }
            .tag(AppTab.incidents)

            NavigationStack {
                ReportsScreen()
            }
            .tabItem {
                Label("Reports", systemImage: "doc.text.magnifyingglass")
            }
            .tag(AppTab.reports)
        }
        .tint(Color("PrimaryTeal"))
        .toolbarBackground(.ultraThinMaterial, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        // Keep data wiring in RootNavigationView to avoid duplicate setup.
    }
}
