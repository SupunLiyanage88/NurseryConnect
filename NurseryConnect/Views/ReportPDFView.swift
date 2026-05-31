//
//  ReportPDFView.swift
//  NurseryConnect
//
//  Created by Supun Liyanage on 28/5/26.
//

import SwiftUI
import Charts

struct ReportPDFView: View {
    let summary: ReportSummary
    let incidentPoints: [ReportInsightsCalculator.IncidentPoint]
    let mealPoints: [ReportInsightsCalculator.MealCompliancePoint]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            headerSection
            highlightsSection
            statsSection
            chartsSection
            momentsSection
            incidentsSection
        }
        .padding(28)
        .frame(width: 612, height: 792, alignment: .topLeading)
        .background(Color.white)
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Daily Report")
                .font(.title2.weight(.bold))
            Text("\(summary.childName) - \(DateFormatters.dateFormatter.string(from: summary.date))")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("Prepared for \(summary.parentName)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var highlightsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Highlights")
                .font(.headline.weight(.semibold))
            ForEach(summary.highlights, id: \.self) { highlight in
                Text("- \(highlight)")
                    .font(.subheadline)
            }
        }
    }

    private var statsSection: some View {
        let sleepTotal = ReportSummaryBuilder.formatDuration(minutes: summary.stats.sleepTotalMinutes)

        return VStack(alignment: .leading, spacing: 8) {
            Text("Daily Snapshot")
                .font(.headline.weight(.semibold))
            HStack(spacing: 18) {
                statBlock(title: "Diary", value: "\(summary.stats.diaryCount)")
                statBlock(title: "Meals", value: "\(summary.stats.mealCount)")
                statBlock(title: "Sleep", value: sleepTotal)
                statBlock(title: "Incidents", value: "\(summary.stats.incidentCount)")
            }
        }
    }

    private func statBlock(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline.weight(.semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var chartsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Trends (last 7 days)")
                .font(.headline.weight(.semibold))

            HStack(spacing: 18) {
                Chart(incidentPoints) { point in
                    BarMark(
                        x: .value("Day", point.dayLabel),
                        y: .value("Incidents", point.count)
                    )
                    .foregroundStyle(Color.orange.gradient)
                }
                .frame(height: 140)

                Chart(mealPoints) { point in
                    LineMark(
                        x: .value("Day", point.dayLabel),
                        y: .value("Meal Compliance", point.rate)
                    )
                    .foregroundStyle(Color("PrimaryTeal"))
                    .interpolationMethod(.catmullRom)
                }
                .chartYScale(domain: 0...100)
                .frame(height: 140)
            }
        }
    }

    private var momentsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Timeline")
                .font(.headline.weight(.semibold))
            ForEach(summary.moments.prefix(6)) { moment in
                Text("\(moment.time) - \(moment.title) - \(moment.notes)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var incidentsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Incidents")
                .font(.headline.weight(.semibold))

            if summary.incidents.isEmpty {
                Text("No incidents recorded.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(summary.incidents.prefix(3)) { incident in
                    Text("\(incident.formattedTime) - \(incident.category.rawValue)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
