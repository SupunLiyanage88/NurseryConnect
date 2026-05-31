//
//  ReportWindowState.swift
//  NurseryConnect
//
//  Created by Supun Liyanage on 5/29/26.
//

import Foundation
import Combine

final class ReportWindowState: ObservableObject {
    @Published var summary: ReportSummary?
    @Published var incidentPoints: [ReportInsightsCalculator.IncidentPoint] = []
    @Published var mealPoints: [ReportInsightsCalculator.MealCompliancePoint] = []

    func update(summary: ReportSummary, incidentPoints: [ReportInsightsCalculator.IncidentPoint], mealPoints: [ReportInsightsCalculator.MealCompliancePoint]) {
        self.summary = summary
        self.incidentPoints = incidentPoints
        self.mealPoints = mealPoints
    }
}
