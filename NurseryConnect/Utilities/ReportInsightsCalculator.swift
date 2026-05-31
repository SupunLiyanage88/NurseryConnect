//
//  ReportInsightsCalculator.swift
//  NurseryConnect
//
//  Created by Supun Liyanage on 5/29/26.
//

import Foundation

struct ReportInsightsCalculator {
    struct IncidentPoint: Identifiable {
        let id = UUID()
        let date: Date
        let dayLabel: String
        let count: Int
    }

    struct MealCompliancePoint: Identifiable {
        let id = UUID()
        let date: Date
        let dayLabel: String
        let rate: Double
    }

    static func incidentTrendPoints(
        incidents: [Incident],
        referenceDate: Date = Date(),
        calendar: Calendar = .current
    ) -> [IncidentPoint] {
        let days = WeeklyInsightsCalculator.lastSevenDays(referenceDate: referenceDate, calendar: calendar)
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = "EEE"

        return days.map { day in
            let count = incidents.filter { calendar.isDate($0.date, inSameDayAs: day) }.count
            return IncidentPoint(date: day, dayLabel: formatter.string(from: day), count: count)
        }
    }

    static func mealCompliancePoints(
        entries: [DiaryEntry],
        referenceDate: Date = Date(),
        calendar: Calendar = .current
    ) -> [MealCompliancePoint] {
        let days = WeeklyInsightsCalculator.lastSevenDays(referenceDate: referenceDate, calendar: calendar)
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = "EEE"

        return days.map { day in
            let dayEntries = entries.filter { calendar.isDate($0.timestamp, inSameDayAs: day) }
            let rate = WeeklyInsightsCalculator.mealSuccessRate(entries: dayEntries) ?? 0
            return MealCompliancePoint(date: day, dayLabel: formatter.string(from: day), rate: rate)
        }
    }
}
