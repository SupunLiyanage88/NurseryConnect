//
//  WeeklyInsightsView.swift
//  NurseryConnect
//
//  Created by Supun Liyanage on 28/5/26.
//

import SwiftUI
import Charts
import Foundation

struct WeeklyInsightsView: View {
    @EnvironmentObject private var dataManager: DataManager
    @EnvironmentObject private var appState: AppState

    // Preview-only override to supply mock data without touching the store.
    var entriesOverride: [DiaryEntry]? = nil

    var body: some View {
        let entries = resolvedEntries
        let moodPoints = WeeklyInsightsCalculator.moodTrendPoints(entries: entries)
        let mealRate = WeeklyInsightsCalculator.mealSuccessRate(entries: entries)

        Group {
            if moodPoints.isEmpty && mealRate == nil {
                ContentUnavailableView(
                    "No insights yet",
                    systemImage: "chart.line.uptrend.xyaxis",
                    description: Text("Add diary entries to see trends for the last seven days.")
                )
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: 16) {
                        moodChart(moodPoints)
                        mealChart(mealRate)
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        moodChart(moodPoints)
                        mealChart(mealRate)
                    }
                }
            }
        }
    }

    // Resolve diary entries for the selected child in the last 7 days.
    private var resolvedEntries: [DiaryEntry] {
        if let entriesOverride {
            return entriesOverride
        }

        guard let child = appState.selectedChild ?? appState.children.first else { return [] }
        let allEntries = dataManager.fetchDiaryEntries(for: child)
        let calendar = Calendar.current
        let startOfWindow = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: Date()))
        return allEntries.filter { entry in
            guard let startOfWindow else { return false }
            return entry.timestamp >= startOfWindow
        }
    }

    // Render a 1-3 mood trend line chart.
    private func moodChart(_ points: [WeeklyInsightsCalculator.MoodPoint]) -> some View {
        SurfaceCard(tint: Color("PrimaryTeal")) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Mood trend")
                    .font(.headline.weight(.semibold))

                Chart(points) { point in
                    LineMark(
                        x: .value("Day", point.dayLabel),
                        y: .value("Mood", point.value)
                    )
                    .foregroundStyle(Color("PrimaryTeal"))
                    .interpolationMethod(.catmullRom)

                    PointMark(
                        x: .value("Day", point.dayLabel),
                        y: .value("Mood", point.value)
                    )
                    .foregroundStyle(Color("PrimaryTeal"))
                }
                .chartYScale(domain: 1...3)
                .frame(height: 180)
                // Provide a summary for assistive technologies.
                .accessibilityLabel(Text("Mood trend chart"))
                .accessibilityValue(Text(moodAccessibilitySummary(points)))
            }
        }
    }

    // Render a single-bar meal success chart when data exists.
    private func mealChart(_ rate: Double?) -> some View {
        SurfaceCard(tint: .orange) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Meal success")
                    .font(.headline.weight(.semibold))

                if let rate {
                    Chart {
                        BarMark(
                            x: .value("Meals", "Success"),
                            y: .value("Percent", rate)
                        )
                        .foregroundStyle(Color.orange.gradient)
                    }
                    .chartYScale(domain: 0...100)
                    .frame(height: 180)
                    // Provide a summary for assistive technologies.
                    .accessibilityLabel(Text("Meal success chart"))
                    .accessibilityValue(Text(mealAccessibilitySummary(rate)))

                    Text("\(Int(rate.rounded()))% of meals were mostly or fully eaten")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("No meal entries recorded")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    // Provide short summaries for VoiceOver users.
    private func moodAccessibilitySummary(_ points: [WeeklyInsightsCalculator.MoodPoint]) -> String {
        guard !points.isEmpty else { return "No mood data" }
        let values = points.map { $0.value }
        let average = values.reduce(0, +) / Double(values.count)
        return "Average mood score \(String(format: "%.1f", average)) out of 3"
    }

    private func mealAccessibilitySummary(_ rate: Double?) -> String {
        guard let rate else { return "No meal entries recorded" }
        return "Meal success rate \(Int(rate.rounded())) percent"
    }
}

#Preview {
    WeeklyInsightsView(entriesOverride: WeeklyInsightsView.previewEntries)
        .padding()
        .background(AppShellBackground())
        .environmentObject(DataManager())
        .environmentObject(AppState())
}

extension WeeklyInsightsView {
    // Lightweight mock data for preview-only rendering.
    static var previewEntries: [DiaryEntry] {
        [
            makeMoodEntry(dayOffset: -6, mood: .happy),
            makeMoodEntry(dayOffset: -4, mood: .unsettled),
            makeMoodEntry(dayOffset: -3, mood: .veryHappy),
            makeMoodEntry(dayOffset: -1, mood: .poorly),
            makeMealEntry(dayOffset: -6, portion: .most),
            makeMealEntry(dayOffset: -4, portion: .half),
            makeMealEntry(dayOffset: -3, portion: .all),
            makeMealEntry(dayOffset: -1, portion: .none)
        ]
    }

    // Create a mock wellbeing entry for previews.
    private static func makeMoodEntry(dayOffset: Int, mood: MoodRating) -> DiaryEntry {
        let date = Calendar.current.date(byAdding: .day, value: dayOffset, to: Date()) ?? Date()
        let entry = DiaryEntry(timestamp: date, type: .wellbeing, notes: "")
        entry.mood = mood
        return entry
    }

    // Create a mock meal entry for previews.
    private static func makeMealEntry(dayOffset: Int, portion: PortionSize) -> DiaryEntry {
        let date = Calendar.current.date(byAdding: .day, value: dayOffset, to: Date()) ?? Date()
        let entry = DiaryEntry(timestamp: date, type: .meal, notes: "")
        entry.portionConsumed = portion
        return entry
    }
}
