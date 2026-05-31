//
//  ContentView.swift
//  NurseryConnectWatch
//
//  Created by Supun Liyanage on 5/29/26.
//

#if os(watchOS)

import SwiftUI

struct WatchContentView: View {
    @EnvironmentObject private var connectivityManager: WatchConnectivityManager

    private var navigationTitle: String {
        connectivityManager.childStatuses.count > 1 ? "My Children" : "My Child"
    }

    var body: some View {
        NavigationStack {
            Group {
                if connectivityManager.isLoading {
                    LoadingView()
                } else if let message = connectivityManager.errorMessage {
                    ErrorView(message: message) {
                        connectivityManager.requestStatus()
                    }
                } else if connectivityManager.childStatuses.count == 1, let status = connectivityManager.childStatuses.first {
                    StatusCardView(status: status)
                } else if !connectivityManager.childStatuses.isEmpty {
                    StatusListView(statuses: connectivityManager.childStatuses)
                } else {
                    EmptyStateView()
                }
            }
            .navigationTitle(navigationTitle)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    if connectivityManager.isLoading {
                        ProgressView()
                            .controlSize(.mini)
                            .accessibilityLabel("Loading")
                    } else {
                        Button {
                            connectivityManager.requestStatus()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                        .accessibilityLabel("Refresh")
                    }
                }
            }
        }
        .task {
            connectivityManager.requestStatus()
        }
    }
}

private struct LoadingView: View {
    var body: some View {
        VStack(spacing: 8) {
            ProgressView()
            Text("Loading status")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct ErrorView: View {
    let message: String
    let retryAction: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            Text(message)
                .font(.caption2)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button("Retry", action: retryAction)
                .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 10)
    }
}

private struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "figure.child")
                .font(.title2)
            Text("No child status yet")
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text("Open the iPhone app and add a child.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 10)
    }
}

private struct StatusCardView: View {
    let status: ChildStatus

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(status.childName)
                .font(.headline)
                .lineLimit(1)

            HStack(spacing: 6) {
                Circle()
                    .fill(status.isAtNursery ? Color.green : Color.gray)
                    .frame(width: 8, height: 8)
                Text(status.isAtNursery ? "At Nursery" : "At Home")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Spacer()
                if status.hasUnreadIncident {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.circle.fill")
                        Text("Incident")
                    }
                    .font(.caption2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.orange.opacity(0.2))
                    .clipShape(Capsule())
                }
            }

            HStack(spacing: 6) {
                Image(systemName: moodIconName(for: status.currentMood))
                    .foregroundStyle(.pink)
                Text(status.currentMood)
                    .font(.caption2)
            }

            HStack(spacing: 6) {
                Image(systemName: "fork.knife")
                    .foregroundStyle(.orange)
                Text(status.lastMealDisplay)
                    .font(.caption2)
            }

            if status.isAtNursery, let arrivalTime = status.arrivalTimeDisplay {
                HStack(spacing: 6) {
                    Image(systemName: "figure.walk.arrival")
                        .foregroundStyle(.blue)
                    Text("Arrived \(arrivalTime)")
                        .font(.caption2)
                }
            }

            Spacer(minLength: 6)

            Text("Updated \(status.lastUpdatedTimeAgo) ago")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
    }

    private func moodIconName(for mood: String) -> String {
        let lowercased = mood.lowercased()
        if lowercased.contains("happy") { return "face.smiling" }
        if lowercased.contains("neutral") { return "face.neutral" }
        if lowercased.contains("unsettled") { return "face.dashed" }
        if lowercased.contains("upset") { return "face.frown" }
        if lowercased.contains("poorly") { return "thermometer" }
        return "face.smiling"
    }
}

private struct StatusListView: View {
    let statuses: [ChildStatus]

    var body: some View {
        List(statuses) { status in
            NavigationLink {
                StatusCardView(status: status)
                    .navigationTitle(status.childName)
            } label: {
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(status.childName)
                            .font(.headline)
                            .lineLimit(1)
                        Text(status.currentMood)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    Spacer()
                    if status.hasUnreadIncident {
                        Image(systemName: "exclamationmark.circle.fill")
                            .foregroundStyle(.orange)
                    }
                }
            }
        }
        .listStyle(.carousel)
    }
}

#endif
