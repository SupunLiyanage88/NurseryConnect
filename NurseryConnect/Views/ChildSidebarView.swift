//
//  ChildSidebarView.swift
//  NurseryConnect
//
//  Created by Supun Liyanage on 28/5/26.
//

import SwiftUI

struct ChildSidebarView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        List {
            Section {
                sidebarTabButton(title: "Home", systemImage: "house.fill", tab: .home)
                sidebarTabButton(title: "Diary", systemImage: "book.pages.fill", tab: .diary)
                sidebarTabButton(title: "Incidents", systemImage: "exclamationmark.shield.fill", tab: .incidents)
                sidebarTabButton(title: "Reports", systemImage: "doc.text.magnifyingglass", tab: .reports)
            } header: {
                Text("Sections")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            Section {
                ForEach(appState.children) { child in
                    Button {
                        appState.selectedChild = child
                    } label: {
                        childRow(for: child)
                    }
                    .buttonStyle(.plain)
                    // Highlight the currently selected child for clarity.
                    .listRowBackground(selectionBackground(for: child))
                    // Provide a single concise label for each child row.
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text("\(child.name), \(child.ageInYears == 1 ? "1 year" : "\(child.ageInYears) years")"))
                    .accessibilityValue(Text(appState.selectedChild?.id == child.id ? "Selected" : "Not selected"))
                }
            } header: {
                Text("Children")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .listStyle(.sidebar)
        .navigationTitle("Children")
        .overlay(emptyStateView)
    }

    private func sidebarTabButton(title: String, systemImage: String, tab: AppTab) -> some View {
        let isSelected = appState.selectedTab == tab

        return Button {
            appState.selectedTab = tab
        } label: {
            Label(title, systemImage: systemImage)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isSelected ? Color("PrimaryTeal") : .primary)
                .padding(.vertical, 6)
        }
        .buttonStyle(.plain)
        .listRowBackground(isSelected ? Color("PrimaryTeal").opacity(0.12) : Color.clear)
        .accessibilityValue(Text(isSelected ? "Selected" : "Not selected"))
    }

    // Keep a simple empty state when no children are loaded yet.
    private var emptyStateView: some View {
        Group {
            if appState.children.isEmpty {
                ContentUnavailableView(
                    "No children available",
                    systemImage: "person.2.slash.fill",
                    description: Text("Mock data will load automatically once the store is ready.")
                )
            }
        }
    }

    private func childRow(for child: Child) -> some View {
        let isSelected = appState.selectedChild?.id == child.id

        return HStack(spacing: 12) {
            Circle()
                .fill(Color("PrimaryTeal").opacity(isSelected ? 0.22 : 0.12))
                .frame(width: 42, height: 42)
                .overlay(
                    Text(initials(for: child))
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Color("PrimaryTeal"))
                )

            VStack(alignment: .leading, spacing: 3) {
                Text(child.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)

                Text(child.ageInYears == 1 ? "1 year" : "\(child.ageInYears) years")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 6)
    }

    // Provide a subtle background for the selected child row.
    private func selectionBackground(for child: Child) -> Color {
        let isSelected = appState.selectedChild?.id == child.id
        return isSelected ? Color("PrimaryTeal").opacity(0.12) : Color.clear
    }

    // Build initials from the child's name for the avatar.
    private func initials(for child: Child) -> String {
        let parts = child.name.split(separator: " ")
        let first = parts.first?.first
        let second = parts.dropFirst().first?.first
        let initials = [first, second]
            .compactMap { $0 }
            .map { String($0) }
            .joined()
        return initials.isEmpty ? "?" : initials.uppercased()
    }
}
