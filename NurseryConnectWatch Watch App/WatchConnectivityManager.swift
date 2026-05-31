//
//  WatchConnectivityManager.swift
//  NurseryConnectWatch
//
//  Created by Supun Hemarathne on 5/29/26.
//

#if os(watchOS)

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
final class WatchConnectivityManager: NSObject, ObservableObject {
    @Published var childStatuses: [ChildStatus] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published private(set) var isActivated: Bool = false

    private let session: WCSession?
    private let decoder = JSONDecoder()
    private let isUITesting = ProcessInfo.processInfo.arguments.contains("ui-testing")

    override init() {
        if WCSession.isSupported() {
            session = WCSession.default
        } else {
            session = nil
        }
        super.init()
        session?.delegate = self
        if isUITesting {
            childStatuses = Self.sampleStatuses()
        } else {
            session?.activate()
        }
    }

    func requestStatus() {
        if isUITesting {
            return
        }

        if isLoading {
            return
        }

        guard let session else {
            errorMessage = "WatchConnectivity not available."
            return
        }

        if session.activationState != .activated {
            session.activate()
            errorMessage = "Connecting to iPhone..."
            return
        }

        if !session.isReachable {
            errorMessage = "iPhone not reachable."
            return
        }

        #if os(iOS)
        if !session.isPaired || !session.isWatchAppInstalled {
            errorMessage = "Companion iPhone app not available."
            return
        }
        #endif

        isLoading = true
        errorMessage = nil

        session.sendMessage(["requestStatus": true], replyHandler: { [weak self] reply in
            guard let self else { return }
            Task { @MainActor in
                self.isLoading = false
                if let data = reply["childStatuses"] as? Data {
                    self.decodeStatuses(from: data)
                } else if let data = reply["childStatus"] as? Data {
                    self.decodeStatus(from: data)
                } else if let message = reply["error"] as? String {
                    self.errorMessage = message
                } else {
                    self.errorMessage = "No status received."
                }
            }
        }, errorHandler: { [weak self] error in
            Task { @MainActor in
                self?.isLoading = false
                self?.errorMessage = error.localizedDescription
            }
        })
    }

    private func decodeStatuses(from data: Data) {
        do {
            let statuses = try decoder.decode([ChildStatus].self, from: data)
            childStatuses = statuses
            errorMessage = nil
        } catch {
            errorMessage = "Unable to read status."
        }
    }

    private func decodeStatus(from data: Data) {
        do {
            let status = try decoder.decode(ChildStatus.self, from: data)
            childStatuses = [status]
            errorMessage = nil
        } catch {
            errorMessage = "Unable to read status."
        }
    }

    private static func sampleStatuses() -> [ChildStatus] {
        [
            ChildStatus(
                id: UUID(),
                childName: "Ava",
                isAtNursery: true,
                currentMood: "Happy",
                lastMealDisplay: "Pasta - Most",
                hasUnreadIncident: false,
                arrivalTimeDisplay: "08:45",
                lastUpdatedTimeAgo: "1m"
            ),
            ChildStatus(
                id: UUID(),
                childName: "Liam",
                isAtNursery: true,
                currentMood: "Neutral",
                lastMealDisplay: "Fruit - Half",
                hasUnreadIncident: true,
                arrivalTimeDisplay: "08:40",
                lastUpdatedTimeAgo: "3m"
            )
        ]
    }
}

extension WatchConnectivityManager: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if let error {
            Task { @MainActor in
                self.errorMessage = error.localizedDescription
            }
        } else {
            Task { @MainActor in
                self.isActivated = activationState == .activated
                if self.isActivated {
                    self.errorMessage = nil
                }
            }
        }
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        Task { @MainActor in
            if !session.isReachable {
                self.errorMessage = "iPhone not reachable."
            } else if self.errorMessage == "iPhone not reachable." {
                self.errorMessage = nil
            }
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        if let data = message["childStatuses"] as? Data {
            Task { @MainActor in
                decodeStatuses(from: data)
            }
            return
        }

        guard let data = message["childStatus"] as? Data else { return }
        Task { @MainActor in
            decodeStatus(from: data)
        }
    }
}

#endif
