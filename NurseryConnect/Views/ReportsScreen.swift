//
//  ReportsScreen.swift
//  NurseryConnect
//
//  Created by Supun Liyanage on 28/5/26.
//

import SwiftUI
import Charts

struct ReportsScreen: View {
    @EnvironmentObject private var dataManager: DataManager
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var reportWindowState: ReportWindowState
    @Environment(\.openWindow) private var openWindow

    @State private var selectedDate = Date()
    @State private var summary: ReportSummary?
    @State private var incidentPoints: [ReportInsightsCalculator.IncidentPoint] = []
    @State private var mealPoints: [ReportInsightsCalculator.MealCompliancePoint] = []
    @State private var savedReports: [URL] = []
    @State private var exportError: String?
    @State private var isExporting = false

    private var selectedChild: Child? {
        appState.selectedChild ?? appState.children.first
    }

    var body: some View {
        Group {
            if let child = selectedChild {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 16) {
                        headerView(for: child)
                        datePickerSection
                        highlightsSection
                        snapshotSection
                        trendsSection
                        timelineSection
                        incidentsSection
                        reportActionsSection
                        savedReportsSection
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 16)
                }
            } else {
                ContentUnavailableView(
                    "No child selected",
                    systemImage: "person.crop.circle.badge.questionmark",
                    description: Text("Choose a child from Home to generate reports.")
                )
                .padding()
            }
        }
        .background(AppShellBackground())
        .navigationTitle("Reports")
        .navigationBarTitleDisplayMode(.large)
        .onAppear(perform: loadReport)
        .onChange(of: selectedChild?.id) { _, _ in
            loadReport()
        }
        .onChange(of: selectedDate) { _, _ in
            loadReport()
        }
    }

    private func headerView(for child: Child) -> some View {
        SurfaceCard(tint: Color("PrimaryTeal")) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Daily report")
                    .font(.headline.weight(.semibold))

                Text("A shareable summary for \(child.name)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                HStack(spacing: 10) {
                    Label(DateFormatters.dateFormatter.string(from: selectedDate), systemImage: "calendar")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.primary.opacity(0.06))
                        .clipShape(Capsule())

                    Label(child.parentName, systemImage: "person.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color("PrimaryTeal"))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color("PrimaryTeal").opacity(0.12))
                        .clipShape(Capsule())
                }
            }
        }
    }

    private var datePickerSection: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeaderView(
                    title: "Report date",
                    subtitle: "Pick a day to summarize"
                )

                DatePicker(
                    "Report date",
                    selection: $selectedDate,
                    displayedComponents: .date
                )
                .datePickerStyle(.compact)
                .labelsHidden()
            }
        }
    }

    private var highlightsSection: some View {
        SurfaceCard(tint: .orange) {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeaderView(
                    title: "Highlights",
                    subtitle: "Daily digest"
                )

                if let summary, !summary.highlights.isEmpty {
                    ForEach(summary.highlights, id: \.self) { highlight in
                        Text("- \(highlight)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text("No highlights available for this day.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var snapshotSection: some View {
        let stats = summary?.stats
        let sleepTotal = ReportSummaryBuilder.formatDuration(minutes: stats?.sleepTotalMinutes ?? 0)

        return VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(
                title: "Snapshot",
                subtitle: "Counts and totals"
            )

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 14)], spacing: 14) {
                StatCard(
                    title: "Diary",
                    value: "\(stats?.diaryCount ?? 0)",
                    icon: "book.pages.fill",
                    color: .blue
                )

                StatCard(
                    title: "Meals",
                    value: "\(stats?.mealCount ?? 0)",
                    icon: "fork.knife",
                    color: .orange
                )

                StatCard(
                    title: "Sleep",
                    value: sleepTotal,
                    icon: "bed.double.fill",
                    color: .purple
                )

                StatCard(
                    title: "Incidents",
                    value: "\(stats?.incidentCount ?? 0)",
                    icon: "exclamationmark.shield.fill",
                    color: .red
                )
            }
        }
    }

    private var trendsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(
                title: "Weekly trends",
                subtitle: "Last 7 days"
            )

            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: 16) {
                    incidentTrendChart
                    mealComplianceChart
                }

                VStack(alignment: .leading, spacing: 16) {
                    incidentTrendChart
                    mealComplianceChart
                }
            }
        }
    }

    private var incidentTrendChart: some View {
        SurfaceCard(tint: .orange) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Incident trend")
                    .font(.headline.weight(.semibold))

                Chart(incidentPoints) { point in
                    BarMark(
                        x: .value("Day", point.dayLabel),
                        y: .value("Incidents", point.count)
                    )
                    .foregroundStyle(Color.orange.gradient)
                }
                .frame(height: 160)
                .accessibilityLabel(Text("Incident trend chart"))
            }
        }
    }

    private var mealComplianceChart: some View {
        SurfaceCard(tint: Color("PrimaryTeal")) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Meal compliance")
                    .font(.headline.weight(.semibold))

                Chart(mealPoints) { point in
                    LineMark(
                        x: .value("Day", point.dayLabel),
                        y: .value("Meal Compliance", point.rate)
                    )
                    .foregroundStyle(Color("PrimaryTeal"))
                    .interpolationMethod(.catmullRom)
                }
                .chartYScale(domain: 0...100)
                .frame(height: 160)
                .accessibilityLabel(Text("Meal compliance chart"))
            }
        }
    }

    private var timelineSection: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeaderView(
                    title: "Timeline",
                    subtitle: "Key diary moments"
                )

                if let summary, !summary.moments.isEmpty {
                    ForEach(summary.moments) { moment in
                        HStack(alignment: .top, spacing: 10) {
                            Text(moment.time)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color("PrimaryTeal"))
                                .frame(width: 60, alignment: .leading)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(moment.title)
                                    .font(.subheadline.weight(.semibold))
                                Text(moment.notes)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                } else {
                    Text("No diary entries found for this day.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var incidentsSection: some View {
        SurfaceCard(tint: .red) {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeaderView(
                    title: "Incidents",
                    subtitle: "Daily alerts"
                )

                if let summary, !summary.incidents.isEmpty {
                    ForEach(summary.incidents) { incident in
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(incident.formattedTime) - \(incident.category.rawValue)")
                                .font(.subheadline.weight(.semibold))
                            Text(incident.incidentDescription)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                } else {
                    Text("No incidents recorded for this day.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var reportActionsSection: some View {
        let hasSummary = summary != nil
        let latestReport = savedReports.first

        return SurfaceCard(tint: Color("PrimaryTeal")) {
            VStack(alignment: .leading, spacing: 14) {
                SectionHeaderView(
                    title: "Report actions",
                    subtitle: "Generate and share"
                )

                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: 12) {
                        actionCard(
                            title: "Generate PDF",
                            subtitle: "Create a printable report",
                            systemImage: "doc.badge.plus",
                            tint: Color("PrimaryTeal")
                        ) {
                            Button {
                                generatePDF()
                            } label: {
                                Label(isExporting ? "Generating..." : "Generate", systemImage: "doc.badge.plus")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.large)
                            .disabled(!hasSummary || isExporting)
                        }

                        actionCard(
                            title: "Open report",
                            subtitle: "See the report in a new window",
                            systemImage: "uiwindow.split.2x1",
                            tint: .orange
                        ) {
                            Button {
                                openReportWindow()
                            } label: {
                                Label("Open", systemImage: "uiwindow.split.2x1")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.large)
                            .disabled(!hasSummary)
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        actionCard(
                            title: "Generate PDF",
                            subtitle: "Create a printable report",
                            systemImage: "doc.badge.plus",
                            tint: Color("PrimaryTeal")
                        ) {
                            Button {
                                generatePDF()
                            } label: {
                                Label(isExporting ? "Generating..." : "Generate", systemImage: "doc.badge.plus")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.large)
                            .disabled(!hasSummary || isExporting)
                        }

                        actionCard(
                            title: "Open report",
                            subtitle: "See the report in a new window",
                            systemImage: "uiwindow.split.2x1",
                            tint: .orange
                        ) {
                            Button {
                                openReportWindow()
                            } label: {
                                Label("Open", systemImage: "uiwindow.split.2x1")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.large)
                            .disabled(!hasSummary)
                        }
                    }
                }

                actionCard(
                    title: "Share latest",
                    subtitle: latestReport?.lastPathComponent ?? "Generate a report to share",
                    systemImage: "square.and.arrow.up",
                    tint: .blue
                ) {
                    if let latestReport {
                        ShareLink(item: latestReport) {
                            Label("Share", systemImage: "square.and.arrow.up")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                    } else {
                        Button {} label: {
                            Label("Share", systemImage: "square.and.arrow.up")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                        .disabled(true)
                    }
                }

                if let exportError {
                    Text(exportError)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
        }
    }

    private func actionCard<Content: View>(
        title: String,
        subtitle: String,
        systemImage: String,
        tint: Color,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        SurfaceCard(tint: tint) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: systemImage)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(tint)
                        .frame(width: 36, height: 36)
                        .background(tint.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.subheadline.weight(.semibold))
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                    Spacer(minLength: 0)
                }

                content()
            }
        }
    }

    private var savedReportsSection: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeaderView(
                    title: "Saved reports",
                    subtitle: "Stored PDFs"
                )

                if savedReports.isEmpty {
                    Text("No reports saved yet.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(savedReports, id: \.self) { url in
                        ShareLink(item: url) {
                            Text(url.lastPathComponent)
                                .font(.caption)
                        }
                    }
                }
            }
        }
    }

    private func loadReport() {
        guard let child = selectedChild else {
            summary = nil
            incidentPoints = []
            mealPoints = []
            savedReports = []
            return
        }

        let diaryEntries = dataManager.fetchDiaryEntries(for: child, on: selectedDate)
        let incidents = dataManager.fetchIncidents(for: child, on: selectedDate)

        summary = ReportSummaryBuilder.build(
            child: child,
            date: selectedDate,
            diaryEntries: diaryEntries,
            incidents: incidents
        )

        let calendar = Calendar.current
        let startOfWindow = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: selectedDate)) ?? selectedDate
        let endOfWindow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: selectedDate))?.addingTimeInterval(-1) ?? selectedDate
        let windowEntries = dataManager.fetchDiaryEntries(for: child, from: startOfWindow, to: endOfWindow)
        let windowIncidents = dataManager.fetchIncidents(for: child, from: startOfWindow, to: endOfWindow)

        incidentPoints = ReportInsightsCalculator.incidentTrendPoints(
            incidents: windowIncidents,
            referenceDate: selectedDate
        )

        mealPoints = ReportInsightsCalculator.mealCompliancePoints(
            entries: windowEntries,
            referenceDate: selectedDate
        )

        savedReports = ReportExportManager.listSavedReports(for: child.name)
        exportError = nil
    }

    private func generatePDF() {
        guard let summary else { return }
        isExporting = true
        exportError = nil

        Task { @MainActor in
            do {
                _ = try ReportExportManager.saveReport(
                    summary: summary,
                    incidentPoints: incidentPoints,
                    mealPoints: mealPoints
                )
                savedReports = ReportExportManager.listSavedReports(for: summary.childName)
            } catch {
                exportError = "Failed to generate the report."
            }
            isExporting = false
        }
    }

    private func openReportWindow() {
        guard let summary else { return }
        reportWindowState.update(summary: summary, incidentPoints: incidentPoints, mealPoints: mealPoints)
        openWindow(id: "report")
    }
}
