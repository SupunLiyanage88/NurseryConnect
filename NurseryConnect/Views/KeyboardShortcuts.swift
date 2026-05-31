//
//  KeyboardShortcuts.swift
//  NurseryConnect
//
//  Created by Supun Liyanage on 28/5/26.
//

import SwiftUI

struct KeyboardShortcuts: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        HStack(spacing: 8) {
            Button("Home") {
                appState.selectedTab = .home
            }
            .keyboardShortcut("1", modifiers: .command)

            Button("Diary") {
                appState.selectedTab = .diary
            }
            .keyboardShortcut("2", modifiers: .command)

            Button("Incidents") {
                appState.selectedTab = .incidents
            }
            .keyboardShortcut("3", modifiers: .command)

            Button("Reports") {
                appState.selectedTab = .reports
            }
            .keyboardShortcut("4", modifiers: .command)
        }
        // Keep buttons invisible while still registering shortcuts.
        .opacity(0.01)
        .frame(width: 1, height: 1)
        .accessibilityHidden(true)
    }
}
