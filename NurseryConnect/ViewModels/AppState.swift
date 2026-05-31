//
//  AppState.swift
//  NurseryConnect
//
//  Created by Supun Liyanage on 5/29/26.
//

import Foundation
import SwiftData
import SwiftUI
import Combine

@MainActor
final class AppState: ObservableObject {
    @Published var children: [Child] = []
    @Published var selectedChild: Child?
    // Tracks the active tab to support keyboard shortcuts and shared routing.
    @Published var selectedTab: AppTab = .home

    func refreshChildren(using dataManager: DataManager) {
        let fetchedChildren = dataManager.fetchChildren()
        children = fetchedChildren

        if let selectedChild,
           fetchedChildren.contains(where: { $0.id == selectedChild.id }) {
            return
        }

        selectedChild = fetchedChildren.first
    }
}

// Shared tab identifiers for consistent routing across iPhone and iPad.
enum AppTab: Hashable {
    case home
    case diary
    case incidents
    case reports
}
