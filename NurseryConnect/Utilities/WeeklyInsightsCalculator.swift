//
//  WeeklyInsightsCalculator.swift
//  NurseryConnect
//
//  Created by Supun Liyanage on 5/29/26.
//

import Foundation

struct WeeklyInsightsSummary {
    // Aggregated output used by WeeklyInsightsView.
    let moodPoints: [WeeklyInsightsCalculator.MoodPoint]
    let mealSuccessRate: Double?
}

struct WeeklyInsightsCalculator {
    struct MoodPoint: Identifiable {
        // Chart-ready mood values per day.
        let id = UUID()
        let date: Date
        let dayLabel: String
        let value: Double
    }

    // Map mood ratings to a 1-3 scale for charting.
    static func moodScore(for mood: MoodRating) -> Double {
        switch mood {
        case .veryHappy, .happy:
            return 3
        case .neutral, .unsettled:
            return 2
        case .upset, .poorly:
            return 1
        }
    }

    // Calculate the average mood score for a set of diary entries.
    static func averageMoodScore(entries: [DiaryEntry]) -> Double? {
        let scores = entries.compactMap { entry -> Double? in
            guard let mood = entry.mood else { return nil }
            return moodScore(for: mood)
        }
        guard !scores.isEmpty else { return nil }
        let total = scores.reduce(0, +)
        return total / Double(scores.count)
    }

    // Calculate the meal success rate (all or most) as a percentage.
    static func mealSuccessRate(entries: [DiaryEntry]) -> Double? {
        let mealEntries = entries.filter { $0.type == .meal }
        let successes = mealEntries.filter { entry in
            guard let portion = entry.portionConsumed else { return false }
            return portion == .all || portion == .most
        }
        guard !mealEntries.isEmpty else { return nil }
        return (Double(successes.count) / Double(mealEntries.count)) * 100
    }

    // Build mood trend points for the last 7 days, skipping empty days.
    static func moodTrendPoints(
        entries: [DiaryEntry],
        referenceDate: Date = Date(),
        calendar: Calendar = .current
    ) -> [MoodPoint] {
        let days = lastSevenDays(referenceDate: referenceDate, calendar: calendar)
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = "EEE"

        return days.compactMap { day in
            let dayEntries = entries.filter { calendar.isDate($0.timestamp, inSameDayAs: day) }
            guard let average = averageMoodScore(entries: dayEntries) else { return nil }
            return MoodPoint(
                date: day,
                dayLabel: formatter.string(from: day),
                value: average
            )
        }
    }

    // Normalize to seven consecutive start-of-day values ending at referenceDate.
    static func lastSevenDays(referenceDate: Date = Date(), calendar: Calendar = .current) -> [Date] {
        let startOfToday = calendar.startOfDay(for: referenceDate)
        return (0..<7).compactMap { offset in
            calendar.date(byAdding: .day, value: offset - 6, to: startOfToday)
        }
    }
}
