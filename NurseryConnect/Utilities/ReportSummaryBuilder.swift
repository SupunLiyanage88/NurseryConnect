//
//  ReportSummaryBuilder.swift
//  NurseryConnect
//
//  Created by Supun Liyanage on 5/29/26.
//

import Foundation

struct ReportMoment: Identifiable {
    let id = UUID()
    let time: String
    let title: String
    let notes: String
}

struct ReportStats {
    let diaryCount: Int
    let mealCount: Int
    let sleepCount: Int
    let activityCount: Int
    let wellbeingCount: Int
    let incidentCount: Int
    let sleepTotalMinutes: Int
}

struct ReportSummary {
    let childName: String
    let parentName: String
    let date: Date
    let diaryEntries: [DiaryEntry]
    let incidents: [Incident]
    let moments: [ReportMoment]
    let highlights: [String]
    let stats: ReportStats
    let moodAverage: Double?
    let mealSuccessRate: Double?
}

struct ReportSummaryBuilder {
    static func build(
        child: Child,
        date: Date,
        diaryEntries: [DiaryEntry],
        incidents: [Incident]
    ) -> ReportSummary {
        let sortedEntries = diaryEntries.sorted { $0.timestamp < $1.timestamp }
        let moments = sortedEntries.map { entry in
            ReportMoment(
                time: entry.formattedTime,
                title: entry.type.rawValue,
                notes: entry.notes.trimmingCharacters(in: .whitespacesAndNewlines)
            )
        }

        let mealEntries = sortedEntries.filter { $0.type == .meal }
        let sleepEntries = sortedEntries.filter { $0.type == .sleep }
        let activityEntries = sortedEntries.filter { $0.type == .activity }
        let wellbeingEntries = sortedEntries.filter { $0.type == .wellbeing }

        let sleepTotalMinutes = sleepEntries.reduce(0) { total, entry in
            guard let start = entry.sleepStart, let end = entry.sleepEnd else { return total }
            let minutes = Int(end.timeIntervalSince(start) / 60)
            return total + max(minutes, 0)
        }

        let moodAverage = WeeklyInsightsCalculator.averageMoodScore(entries: wellbeingEntries)
        let mealSuccessRate = WeeklyInsightsCalculator.mealSuccessRate(entries: mealEntries)

        let stats = ReportStats(
            diaryCount: sortedEntries.count,
            mealCount: mealEntries.count,
            sleepCount: sleepEntries.count,
            activityCount: activityEntries.count,
            wellbeingCount: wellbeingEntries.count,
            incidentCount: incidents.count,
            sleepTotalMinutes: sleepTotalMinutes
        )

        let highlights = buildHighlights(
            date: date,
            entries: sortedEntries,
            incidents: incidents,
            sleepTotalMinutes: sleepTotalMinutes,
            moodAverage: moodAverage,
            mealSuccessRate: mealSuccessRate
        )

        return ReportSummary(
            childName: child.name,
            parentName: child.parentName,
            date: date,
            diaryEntries: sortedEntries,
            incidents: incidents,
            moments: moments,
            highlights: highlights,
            stats: stats,
            moodAverage: moodAverage,
            mealSuccessRate: mealSuccessRate
        )
    }

    private static func buildHighlights(
        date: Date,
        entries: [DiaryEntry],
        incidents: [Incident],
        sleepTotalMinutes: Int,
        moodAverage: Double?,
        mealSuccessRate: Double?
    ) -> [String] {
        var highlights: [String] = []

        if let arrival = entries.first(where: { $0.type == .arrival }) {
            highlights.append("Arrival at \(arrival.formattedTime).")
        }

        if let departure = entries.last(where: { $0.type == .departure }) {
            highlights.append("Departure recorded at \(departure.formattedTime).")
        }

        if let activity = entries.first(where: { $0.type == .activity }) {
            let notes = activity.notes.trimmingCharacters(in: .whitespacesAndNewlines)
            if notes.isEmpty {
                highlights.append("Activity highlight recorded.")
            } else {
                highlights.append("Activity highlight: \(notes)")
            }
        }

        if sleepTotalMinutes > 0 {
            highlights.append("Total sleep: \(formatDuration(minutes: sleepTotalMinutes)).")
        }

        if let moodAverage {
            highlights.append("Average mood: \(String(format: "%.1f", moodAverage)) out of 3.")
        }

        if let mealSuccessRate {
            highlights.append("Meal success: \(Int(mealSuccessRate.rounded()))% of meals mostly or fully eaten.")
        }

        if !incidents.isEmpty {
            highlights.append("\(incidents.count) incident\(incidents.count == 1 ? "" : "s") logged.")
        }

        if highlights.isEmpty {
            highlights.append("No diary entries recorded for \(DateFormatters.dateFormatter.string(from: date)).")
        }

        return highlights
    }

    static func formatDuration(minutes: Int) -> String {
        let hours = minutes / 60
        let remainder = minutes % 60
        if hours == 0 {
            return "\(remainder)m"
        }
        return "\(hours)h \(remainder)m"
    }
}
