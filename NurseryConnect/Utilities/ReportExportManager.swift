//
//  ReportExportManager.swift
//  NurseryConnect
//
//  Created by Supun Liyanage on 5/29/26.
//

import Foundation
import SwiftUI
import UIKit

enum ReportExportError: Error {
    case renderFailed
}

struct ReportExportManager {
    static func saveReport(
        summary: ReportSummary,
        incidentPoints: [ReportInsightsCalculator.IncidentPoint],
        mealPoints: [ReportInsightsCalculator.MealCompliancePoint]
    ) throws -> URL {
        let fileName = reportFileName(childName: summary.childName, date: summary.date)
        let fileURL = reportsDirectory().appendingPathComponent(fileName)

        let view = ReportPDFView(
            summary: summary,
            incidentPoints: incidentPoints,
            mealPoints: mealPoints
        )

        let renderer = ImageRenderer(content: view)
        renderer.proposedSize = ProposedViewSize(width: 612, height: 792)
        renderer.scale = 2

        guard let image = renderer.uiImage else {
            throw ReportExportError.renderFailed
        }

        let bounds = CGRect(origin: .zero, size: image.size)
        let pdfRenderer = UIGraphicsPDFRenderer(bounds: bounds)
        let data = pdfRenderer.pdfData { context in
            context.beginPage()
            image.draw(at: .zero)
        }

        guard !data.isEmpty else {
            throw ReportExportError.renderFailed
        }

        try data.write(to: fileURL, options: .atomic)
        return fileURL
    }

    static func listSavedReports(for childName: String) -> [URL] {
        let directory = reportsDirectory()
        let prefix = reportPrefix(childName: childName)

        guard let files = try? FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: [.creationDateKey],
            options: [.skipsHiddenFiles]
        ) else {
            return []
        }

        return files
            .filter { $0.lastPathComponent.hasPrefix(prefix) && $0.pathExtension.lowercased() == "pdf" }
            .sorted(by: { lhs, rhs in
                let leftDate = (try? lhs.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? .distantPast
                let rightDate = (try? rhs.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? .distantPast
                return leftDate > rightDate
            })
    }

    private static func reportsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private static func reportFileName(childName: String, date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let safeName = childName
            .replacingOccurrences(of: " ", with: "-")
            .replacingOccurrences(of: "/", with: "-")
        return "Report-\(safeName)-\(formatter.string(from: date)).pdf"
    }

    private static func reportPrefix(childName: String) -> String {
        let safeName = childName
            .replacingOccurrences(of: " ", with: "-")
            .replacingOccurrences(of: "/", with: "-")
        return "Report-\(safeName)-"
    }
}
