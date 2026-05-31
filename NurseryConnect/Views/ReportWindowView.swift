//
//  ReportWindowView.swift
//  NurseryConnect
//
//  Created by Supun Liyanage on 28/5/26.
//

import SwiftUI

struct ReportWindowView: View {
    @EnvironmentObject private var reportWindowState: ReportWindowState

    var body: some View {
        Group {
            if let summary = reportWindowState.summary {
                ScrollView {
                    ReportPDFView(
                        summary: summary,
                        incidentPoints: reportWindowState.incidentPoints,
                        mealPoints: reportWindowState.mealPoints
                    )
                    .padding()
                }
                .background(AppShellBackground())
                .navigationTitle("Report")
            } else {
                ContentUnavailableView(
                    "No report selected",
                    systemImage: "doc.text.magnifyingglass",
                    description: Text("Generate a report and open it in a new window.")
                )
                .padding()
            }
        }
    }
}
