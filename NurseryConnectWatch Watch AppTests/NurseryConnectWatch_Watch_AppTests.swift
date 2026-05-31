//
//  NurseryConnectWatch_Watch_AppTests.swift
//  NurseryConnectWatch Watch AppTests
//
//  Created by Supun Hemarathne on 5/30/26.
//

import Foundation
import Testing
@testable import NurseryConnectWatch_Watch_App

struct NurseryConnectWatch_Watch_AppTests {

    @Test func childStatusCodableRoundTrip() async throws {
        let status = ChildStatus(
            id: UUID(),
            childName: "Ava",
            isAtNursery: true,
            currentMood: "Happy",
            lastMealDisplay: "Pasta - Most",
            hasUnreadIncident: true,
            arrivalTimeDisplay: "08:45",
            lastUpdatedTimeAgo: "1m"
        )

        let data = try JSONEncoder().encode(status)
        let decoded = try JSONDecoder().decode(ChildStatus.self, from: data)

        #expect(decoded.id == status.id)
        #expect(decoded.childName == "Ava")
        #expect(decoded.isAtNursery)
        #expect(decoded.currentMood == "Happy")
        #expect(decoded.lastMealDisplay == "Pasta - Most")
        #expect(decoded.hasUnreadIncident)
        #expect(decoded.arrivalTimeDisplay == "08:45")
        #expect(decoded.lastUpdatedTimeAgo == "1m")
    }

    @Test func childStatusArrayCodableRoundTrip() async throws {
        let statuses = [
            ChildStatus(
                id: UUID(),
                childName: "Ava",
                isAtNursery: true,
                currentMood: "Happy",
                lastMealDisplay: "Pasta - Most",
                hasUnreadIncident: false,
                arrivalTimeDisplay: "08:45",
                lastUpdatedTimeAgo: "2m"
            ),
            ChildStatus(
                id: UUID(),
                childName: "Liam",
                isAtNursery: false,
                currentMood: "Neutral",
                lastMealDisplay: "Fruit - Half",
                hasUnreadIncident: true,
                arrivalTimeDisplay: nil,
                lastUpdatedTimeAgo: "5m"
            )
        ]

        let data = try JSONEncoder().encode(statuses)
        let decoded = try JSONDecoder().decode([ChildStatus].self, from: data)

        #expect(decoded.count == 2)
        #expect(decoded[0].childName == "Ava")
        #expect(decoded[1].childName == "Liam")
    }

}
