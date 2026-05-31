//
//  NurseryConnectTests.swift
//  NurseryConnectTests
//
//  Created by Supun Hemarathne on 5/31/26.
//

import Foundation
import Testing
@testable import NurseryConnect

struct NurseryConnectTests {

    @Test func diaryEntryComputedProperties() async throws {
        let entry = DiaryEntry(timestamp: Date(), type: .meal, notes: "Lunch")

        #expect(entry.type == .meal)
        entry.type = .sleep
        #expect(entry.type == .sleep)

        entry.portionConsumed = .most
        #expect(entry.portionConsumed == .most)

        entry.nappyType = .wet
        #expect(entry.nappyType == .wet)

        entry.mood = .happy
        #expect(entry.mood == .happy)
    }

    @Test func diaryEntrySleepDurationFormatting() async throws {
        let calendar = Calendar(identifier: .gregorian)
        let start = calendar.date(from: DateComponents(year: 2026, month: 5, day: 31, hour: 9, minute: 0))!
        let end = calendar.date(from: DateComponents(year: 2026, month: 5, day: 31, hour: 10, minute: 30))!

        let entry = DiaryEntry(timestamp: start, type: .sleep, notes: "Nap")
        #expect(entry.sleepDurationFormatted == "N/A")

        entry.sleepStart = start
        entry.sleepEnd = end
        #expect(entry.sleepDurationFormatted == "1h 30m")
    }

    @Test func incidentAcknowledgementUpdatesState() async throws {
        let incident = Incident(
            date: Date(),
            category: .minorAccident,
            incidentDescription: "Trip",
            actionTaken: "Cleaned",
            witnesses: "Staff",
            location: "Play area"
        )

        #expect(incident.isAcknowledged == false)
        #expect(incident.acknowledgedDate == nil)

        incident.acknowledge()

        #expect(incident.isAcknowledged == true)
        #expect(incident.acknowledgedDate != nil)
        #expect(incident.formattedAcknowledgedDate != "Not acknowledged")
    }

    @Test func weeklyInsightsCalculations() async throws {
        let moodEntry1 = DiaryEntry(timestamp: Date(), type: .wellbeing, notes: "Mood")
        moodEntry1.mood = .happy
        let moodEntry2 = DiaryEntry(timestamp: Date(), type: .wellbeing, notes: "Mood")
        moodEntry2.mood = .veryHappy

        #expect(WeeklyInsightsCalculator.moodScore(for: .happy) == 3)
        let average = WeeklyInsightsCalculator.averageMoodScore(entries: [moodEntry1, moodEntry2])
        #expect(average == 3)

        let mealEntry1 = DiaryEntry(timestamp: Date(), type: .meal, notes: "Lunch")
        mealEntry1.portionConsumed = .all
        let mealEntry2 = DiaryEntry(timestamp: Date(), type: .meal, notes: "Snack")
        mealEntry2.portionConsumed = .little
        let mealEntry3 = DiaryEntry(timestamp: Date(), type: .meal, notes: "Dinner")
        mealEntry3.portionConsumed = .most

        let rate = WeeklyInsightsCalculator.mealSuccessRate(entries: [mealEntry1, mealEntry2, mealEntry3])
        #expect(abs((rate ?? 0) - ((2.0 / 3.0) * 100)) < 0.001)
    }

    @Test func weeklyTrendPointsAndWindow() async throws {
        let calendar = Calendar(identifier: .gregorian)
        let referenceDate = calendar.date(from: DateComponents(year: 2026, month: 5, day: 31, hour: 12))!
        let todayEntry = DiaryEntry(timestamp: referenceDate, type: .wellbeing, notes: "Mood")
        todayEntry.mood = .neutral
        let yesterday = calendar.date(byAdding: .day, value: -1, to: referenceDate)!
        let yesterdayEntry = DiaryEntry(timestamp: yesterday, type: .wellbeing, notes: "Mood")
        yesterdayEntry.mood = .unsettled

        let points = WeeklyInsightsCalculator.moodTrendPoints(
            entries: [todayEntry, yesterdayEntry],
            referenceDate: referenceDate,
            calendar: calendar
        )

        #expect(points.count == 2)

        let days = WeeklyInsightsCalculator.lastSevenDays(referenceDate: referenceDate, calendar: calendar)
        #expect(days.count == 7)
        #expect(calendar.isDate(days.last!, inSameDayAs: referenceDate))
    }

    @Test func reportInsightsPoints() async throws {
        let calendar = Calendar(identifier: .gregorian)
        let referenceDate = calendar.date(from: DateComponents(year: 2026, month: 5, day: 31, hour: 9))!
        let sameDayIncident = Incident(
            date: referenceDate,
            category: .nearMiss,
            incidentDescription: "Near miss",
            actionTaken: "Noted",
            witnesses: "Staff",
            location: "Hall"
        )
        let entries: [DiaryEntry] = {
            let entry = DiaryEntry(timestamp: referenceDate, type: .meal, notes: "Breakfast")
            entry.portionConsumed = .all
            return [entry]
        }()

        let incidentPoints = ReportInsightsCalculator.incidentTrendPoints(
            incidents: [sameDayIncident],
            referenceDate: referenceDate,
            calendar: calendar
        )
        #expect(incidentPoints.count == 7)
        #expect(incidentPoints.last?.count == 1)

        let mealPoints = ReportInsightsCalculator.mealCompliancePoints(
            entries: entries,
            referenceDate: referenceDate,
            calendar: calendar
        )
        #expect(mealPoints.count == 7)
        #expect(mealPoints.last?.rate == 100)
    }

    @Test func reportSummaryBuilderBuildsHighlightsAndStats() async throws {
        let calendar = Calendar(identifier: .gregorian)
        let date = calendar.date(from: DateComponents(year: 2026, month: 5, day: 31, hour: 8))!
        let child = Child(name: "Ava", dateOfBirth: date, parentName: "Sam")

        let arrival = DiaryEntry(timestamp: date, type: .arrival, notes: "")
        let activity = DiaryEntry(timestamp: date.addingTimeInterval(3600), type: .activity, notes: "Painting")
        let sleep = DiaryEntry(timestamp: date.addingTimeInterval(7200), type: .sleep, notes: "Nap")
        sleep.sleepStart = date.addingTimeInterval(7200)
        sleep.sleepEnd = date.addingTimeInterval(9000)
        let wellbeing = DiaryEntry(timestamp: date.addingTimeInterval(10_800), type: .wellbeing, notes: "")
        wellbeing.mood = .happy

        let incident = Incident(
            date: date,
            category: .firstAid,
            incidentDescription: "Bump",
            actionTaken: "Ice pack",
            witnesses: "Staff",
            location: "Play area"
        )

        let summary = ReportSummaryBuilder.build(
            child: child,
            date: date,
            diaryEntries: [arrival, activity, sleep, wellbeing],
            incidents: [incident]
        )

        #expect(summary.stats.diaryCount == 4)
        #expect(summary.stats.sleepCount == 1)
        #expect(summary.stats.activityCount == 1)
        #expect(summary.stats.wellbeingCount == 1)
        #expect(summary.stats.incidentCount == 1)
        #expect(summary.stats.sleepTotalMinutes == 30)

        #expect(summary.highlights.contains { $0.hasPrefix("Arrival at ") })
        #expect(summary.highlights.contains("Activity highlight: Painting"))
        #expect(summary.highlights.contains { $0.hasPrefix("Total sleep: ") })
        #expect(summary.highlights.contains("1 incident logged."))
    }

}
