//
//  WatchConnectivityPhoneManager.swift
//  NurseryConnect
//
//  Created by Supun Liyanage on 5/29/26.
//

#if os(iOS)

import Foundation
import WatchConnectivity
import Combine

struct ChildStatus: Codable, Identifiable {
    let id: UUID
    let childName: String
    let isAtNursery: Bool
    let currentMood: String
    let lastMealDisplay: String
    let hasUnreadIncident: Bool
    let arrivalTimeDisplay: String?
    let lastUpdatedTimeAgo: String
}

@MainActor
final class WatchConnectivityPhoneManager: NSObject, ObservableObject {
    static let shared = WatchConnectivityPhoneManager()

    private let session: WCSession?
    private let encoder = JSONEncoder()
    private let relativeFormatter = RelativeDateTimeFormatter()

    private var appState: AppState?
    private var dataManager: DataManager?

    private override init() {
        if WCSession.isSupported() {
            session = WCSession.default
        } else {
            session = nil
        }
        super.init()
        session?.delegate = self
        session?.activate()
        relativeFormatter.unitsStyle = .abbreviated
    }

    func configure(appState: AppState, dataManager: DataManager) {
        self.appState = appState
        self.dataManager = dataManager
    }

    private func buildStatuses() -> [ChildStatus] {
        guard let dataManager else { return [] }
        let children = appState?.children ?? []

        if children.isEmpty, let selectedChild = appState?.selectedChild {
            return [buildStatus(for: selectedChild, dataManager: dataManager)]
        }

        return children.map { child in
            buildStatus(for: child, dataManager: dataManager)
        }
    }

    private func buildStatus(for child: Child, dataManager: DataManager) -> ChildStatus {

        let today = Date()
        let todaysEntries = dataManager.fetchDiaryEntries(for: child, on: today)
        let todaysIncidents = dataManager.fetchIncidents(for: child, on: today)

        let moodEntry = todaysEntries.first(where: { $0.type == .wellbeing })
        let currentMood = moodEntry?.mood?.rawValue ?? "No update"

        let mealEntry = todaysEntries.first(where: { $0.type == .meal })
        let mealDisplay = mealDisplayText(from: mealEntry)

        let hasUnreadIncident = todaysIncidents.contains { !$0.isAcknowledged }

        let arrivalEntry = todaysEntries.first(where: { $0.type == .arrival })
        let departureEntry = todaysEntries.first(where: { $0.type == .departure })

        let arrivalTime = arrivalEntry?.timestamp
        let departureTime = departureEntry?.timestamp

        let isAtNursery: Bool
        if let arrivalTime {
            if let departureTime {
                isAtNursery = arrivalTime > departureTime
            } else {
                isAtNursery = true
            }
        } else {
            isAtNursery = false
        }

        let arrivalTimeDisplay = (isAtNursery && arrivalTime != nil)
            ? DateFormatters.timeFormatter.string(from: arrivalTime ?? Date())
            : nil

        return ChildStatus(
            id: child.id,
            childName: child.name,
            isAtNursery: isAtNursery,
            currentMood: currentMood,
            lastMealDisplay: mealDisplay,
            hasUnreadIncident: hasUnreadIncident,
            arrivalTimeDisplay: arrivalTimeDisplay,
            lastUpdatedTimeAgo: relativeTime(from: Date())
        )
    }

    private func relativeTime(from date: Date) -> String {
        relativeFormatter.localizedString(for: date, relativeTo: Date())
    }

    private func mealDisplayText(from entry: DiaryEntry?) -> String {
        guard let entry else { return "No meal logged" }
        let food = entry.foodOffered?.trimmingCharacters(in: .whitespacesAndNewlines)
        let portion = entry.portionConsumed?.rawValue

        if let food, !food.isEmpty, let portion {
            return "\(food) - \(portion)"
        }
        if let food, !food.isEmpty {
            return food
        }
        if let portion {
            return portion
        }
        return "No meal logged"
    }
}

extension WatchConnectivityPhoneManager: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        // No-op
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) { }

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String : Any], replyHandler: @escaping ([String : Any]) -> Void) {
        guard message["requestStatus"] as? Bool == true else {
            replyHandler(["error": "Unknown request."])
            return
        }

        Task { @MainActor in
            do {
                let statuses = buildStatuses()
                let data = try encoder.encode(statuses)
                replyHandler(["childStatuses": data])
            } catch {
                replyHandler(["error": "Unable to encode status."])
            }
        }
    }
}

#endif
