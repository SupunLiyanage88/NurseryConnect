//
//  MockDataPreloader.swift
//  NurseryConnect
//
//  Created by Supun Liyanage on 4/3/26.
//

import Foundation
import SwiftData

struct MockDataPreloader {
    static func preloadIfNeeded(modelContext: ModelContext) {
        // Check if data already exists
        let childDescriptor = FetchDescriptor<Child>()
        guard let existingChildren = try? modelContext.fetch(childDescriptor), existingChildren.isEmpty else {
            print("Mock data already loaded, skipping...")
            return
        }
        
        print("Preloading mock data...")
        
        // Create two new children (Sophie and Ethan) with entries for yesterday and today
        let sophie = Child(
            name: "Sophie Clarke",
            dateOfBirth: Calendar.current.date(byAdding: .year, value: -3, to: Date())!,
            parentName: "Parent One",
            profileImageName: "person.circle.fill"
        )
        modelContext.insert(sophie)

        let ethan = Child(
            name: "Ethan Roberts",
            dateOfBirth: Calendar.current.date(byAdding: .year, value: -4, to: Date())!,
            parentName: "Parent Two",
            profileImageName: "person.circle.fill"
        )
        modelContext.insert(ethan)

        // Create entries for yesterday and today for both children
        let calendar = Calendar.current
        let now = Date()
        let yesterday = calendar.date(byAdding: .day, value: -1, to: now)!

        // Sophie - yesterday
        let sophieArrivalYesterday = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 8, minute: 20, second: 0, of: yesterday)!,
            type: .arrival,
            notes: "Sophie arrived yesterday morning"
        )
        sophieArrivalYesterday.child = sophie
        sophie.diaryEntries.append(sophieArrivalYesterday)

        let sophieWellbeingYesterday = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 11, minute: 10, second: 0, of: yesterday)!,
            type: .wellbeing,
            notes: "Wellbeing check"
        )
        sophieWellbeingYesterday.child = sophie
        sophieWellbeingYesterday.mood = .happy
        sophie.diaryEntries.append(sophieWellbeingYesterday)

        // Sophie - today
        let sophieArrivalToday = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 8, minute: 25, second: 0, of: now)!,
            type: .arrival,
            notes: "Sophie arrived today"
        )
        sophieArrivalToday.child = sophie
        sophie.diaryEntries.append(sophieArrivalToday)

        let sophieWellbeingToday = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 11, minute: 5, second: 0, of: now)!,
            type: .wellbeing,
            notes: "Midday wellbeing check"
        )
        sophieWellbeingToday.child = sophie
        sophieWellbeingToday.mood = .veryHappy
        sophie.diaryEntries.append(sophieWellbeingToday)

        // Ethan - yesterday
        let ethanArrivalYesterday = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 8, minute: 15, second: 0, of: yesterday)!,
            type: .arrival,
            notes: "Ethan arrived yesterday"
        )
        ethanArrivalYesterday.child = ethan
        ethan.diaryEntries.append(ethanArrivalYesterday)

        let ethanWellbeingYesterday = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 11, minute: 20, second: 0, of: yesterday)!,
            type: .wellbeing,
            notes: "Wellbeing check"
        )
        ethanWellbeingYesterday.child = ethan
        ethanWellbeingYesterday.mood = .neutral
        ethan.diaryEntries.append(ethanWellbeingYesterday)

        // Ethan - today
        let ethanArrivalToday = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 8, minute: 30, second: 0, of: now)!,
            type: .arrival,
            notes: "Ethan arrived today"
        )
        ethanArrivalToday.child = ethan
        ethan.diaryEntries.append(ethanArrivalToday)

        let ethanWellbeingToday = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 11, minute: 15, second: 0, of: now)!,
            type: .wellbeing,
            notes: "Midday wellbeing check"
        )
        ethanWellbeingToday.child = ethan
        ethanWellbeingToday.mood = .happy
        ethan.diaryEntries.append(ethanWellbeingToday)

        

        // Create another child (Li) with a full week of entries
        let li = Child(
            name: "Li Chen",
            dateOfBirth: calendar.date(byAdding: .year, value: -2, to: now)!,
            parentName: "Dantha Munaweera",
            profileImageName: "person.circle.fill"
        )
        modelContext.insert(li)

        for dayOffset in (-6...0) {
            guard let day = calendar.date(byAdding: .day, value: dayOffset, to: now) else { continue }

            let liArrival = DiaryEntry(
                timestamp: calendar.date(bySettingHour: 8, minute: 20, second: 0, of: day)!,
                type: .arrival,
                notes: "Li arrived settled and joined the morning routine."
            )
            liArrival.child = li
            li.diaryEntries.append(liArrival)

            let liActivity = DiaryEntry(
                timestamp: calendar.date(bySettingHour: 9, minute: 40, second: 0, of: day)!,
                type: .activity,
                notes: "Circle time and learning activity focused on colors and shapes."
            )
            liActivity.child = li
            li.diaryEntries.append(liActivity)

            let liMeal = DiaryEntry(
                timestamp: calendar.date(bySettingHour: 11, minute: 30, second: 0, of: day)!,
                type: .meal,
                notes: "Lunch"
            )
            liMeal.child = li
            liMeal.foodOffered = "Pasta with vegetables and fruit"
            liMeal.portionConsumed = dayOffset % 2 == 0 ? .most : .all
            li.diaryEntries.append(liMeal)

            let liWellbeing = DiaryEntry(
                timestamp: calendar.date(bySettingHour: 12, minute: 15, second: 0, of: day)!,
                type: .wellbeing,
                notes: "Midday wellbeing check"
            )
            liWellbeing.child = li
            liWellbeing.mood = dayOffset % 3 == 0 ? .veryHappy : .happy
            li.diaryEntries.append(liWellbeing)

            let liSleep = DiaryEntry(
                timestamp: calendar.date(bySettingHour: 12, minute: 45, second: 0, of: day)!,
                type: .sleep,
                notes: "Afternoon rest time."
            )
            liSleep.child = li
            liSleep.sleepStart = calendar.date(bySettingHour: 12, minute: 45, second: 0, of: day)
            liSleep.sleepEnd = calendar.date(bySettingHour: 13, minute: 30, second: 0, of: day)
            li.diaryEntries.append(liSleep)

            let liDeparture = DiaryEntry(
                timestamp: calendar.date(bySettingHour: 16, minute: 10, second: 0, of: day)!,
                type: .departure,
                notes: "Li departed with a smile at pickup time."
            )
            liDeparture.child = li
            li.diaryEntries.append(liDeparture)
        }

        // Create three children with low, mixed, and high day patterns
        let ava = Child(
            name: "Ava Brooks",
            dateOfBirth: calendar.date(byAdding: .year, value: -3, to: now)!,
            parentName: "Dantha Munaweera",
            profileImageName: "person.circle.fill"
        )
        modelContext.insert(ava)

        let noah = Child(
            name: "Noah Rivera",
            dateOfBirth: calendar.date(byAdding: .year, value: -4, to: now)!,
            parentName: "Dantha Munaweera",
            profileImageName: "person.circle.fill"
        )
        modelContext.insert(noah)

        let maya = Child(
            name: "Maya Singh",
            dateOfBirth: calendar.date(byAdding: .year, value: -2, to: now)!,
            parentName: "Dantha Munaweera",
            profileImageName: "person.circle.fill"
        )
        modelContext.insert(maya)

        let lowMoodPattern: [MoodRating] = [.poorly, .upset, .unsettled, .poorly, .upset, .unsettled, .poorly]
        let mixedMoodPattern: [MoodRating] = [.happy, .neutral, .unsettled, .happy, .neutral, .veryHappy, .happy]
        let highMoodPattern: [MoodRating] = [.veryHappy, .happy, .veryHappy, .happy, .veryHappy, .happy, .veryHappy]
        let lowMealPattern: [PortionSize] = [.none, .little, .half, .none, .little, .half, .none]
        let mixedMealPattern: [PortionSize] = [.half, .most, .little, .most, .half, .all, .most]
        let highMealPattern: [PortionSize] = [.most, .all, .most, .all, .most, .all, .most]

        for (index, dayOffset) in (-6...0).enumerated() {
            guard let day = calendar.date(byAdding: .day, value: dayOffset, to: now) else { continue }

            addDailyEntries(
                for: ava,
                day: day,
                mood: lowMoodPattern[index],
                portion: lowMealPattern[index],
                activityNote: "Needed extra reassurance during activities and preferred quiet play.",
                calendar: calendar
            )

            addDailyEntries(
                for: noah,
                day: day,
                mood: mixedMoodPattern[index],
                portion: mixedMealPattern[index],
                activityNote: "Joined group time and completed a small puzzle activity.",
                calendar: calendar
            )

            addDailyEntries(
                for: maya,
                day: day,
                mood: highMoodPattern[index],
                portion: highMealPattern[index],
                activityNote: "Led a group game and enjoyed creative art time.",
                calendar: calendar
            )

            if dayOffset == -4 {
                let incidentLow = Incident(
                    date: calendar.date(bySettingHour: 10, minute: 20, second: 0, of: day)!,
                    category: .minorAccident,
                    incidentDescription: "Ava stumbled while moving between stations and grazed her knee.",
                    actionTaken: "Cleaned the graze, applied a plaster, and notified parent at pickup.",
                    witnesses: "Key worker",
                    location: "Main playroom"
                )
                incidentLow.child = ava
                ava.incidents.append(incidentLow)
            }

            if dayOffset == -2 {
                let incidentMixed = Incident(
                    date: calendar.date(bySettingHour: 14, minute: 5, second: 0, of: day)!,
                    category: .firstAid,
                    incidentDescription: "Noah bumped his elbow on a table edge during tidy up.",
                    actionTaken: "Applied a cold compress and monitored for 15 minutes.",
                    witnesses: "Room leader",
                    location: "Snack area"
                )
                incidentMixed.child = noah
                noah.incidents.append(incidentMixed)
            }

            if dayOffset == 0 {
                let incident1 = Incident(
                    date: calendar.date(bySettingHour: 9, minute: 55, second: 0, of: day)!,
                    category: .firstAid,
                    incidentDescription: "Ava slipped while moving between stations and hit her elbow.",
                    actionTaken: "Checked for swelling, applied cold compress, and monitored closely.",
                    witnesses: "Key worker",
                    location: "Main playroom"
                )
                incident1.child = ava
                ava.incidents.append(incident1)

                let incident2 = Incident(
                    date: calendar.date(bySettingHour: 12, minute: 25, second: 0, of: day)!,
                    category: .minorAccident,
                    incidentDescription: "Ava became unsettled at lunch and bumped her knee under the table.",
                    actionTaken: "Comforted, checked for bruising, and informed parent immediately.",
                    witnesses: "Room leader",
                    location: "Lunch room"
                )
                incident2.child = ava
                ava.incidents.append(incident2)

                let incident3 = Incident(
                    date: calendar.date(bySettingHour: 15, minute: 10, second: 0, of: day)!,
                    category: .medicalIncident,
                    incidentDescription: "Ava reported feeling unwell and had a temperature.",
                    actionTaken: "Provided quiet rest, monitored temperature, and requested early pickup.",
                    witnesses: "Senior staff",
                    location: "Quiet area"
                )
                incident3.child = ava
                ava.incidents.append(incident3)
            }
        }
        
        try? modelContext.save()
        print("Mock data preloaded successfully!")
    }

    private static func addDailyEntries(
        for child: Child,
        day: Date,
        mood: MoodRating,
        portion: PortionSize,
        activityNote: String,
        calendar: Calendar
    ) {
        let arrival = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 8, minute: 15, second: 0, of: day)!,
            type: .arrival,
            notes: "Arrival and morning settling in."
        )
        arrival.child = child
        child.diaryEntries.append(arrival)

        let activity = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 9, minute: 35, second: 0, of: day)!,
            type: .activity,
            notes: activityNote
        )
        activity.child = child
        child.diaryEntries.append(activity)

        let meal = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 11, minute: 45, second: 0, of: day)!,
            type: .meal,
            notes: "Lunch"
        )
        meal.child = child
        meal.foodOffered = "Vegetable rice with fruit"
        meal.portionConsumed = portion
        child.diaryEntries.append(meal)

        let wellbeing = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 12, minute: 10, second: 0, of: day)!,
            type: .wellbeing,
            notes: "Wellbeing check"
        )
        wellbeing.child = child
        wellbeing.mood = mood
        child.diaryEntries.append(wellbeing)

        let sleep = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 12, minute: 50, second: 0, of: day)!,
            type: .sleep,
            notes: "Rested in the quiet area."
        )
        sleep.child = child
        sleep.sleepStart = calendar.date(bySettingHour: 12, minute: 50, second: 0, of: day)
        sleep.sleepEnd = calendar.date(bySettingHour: 13, minute: 30, second: 0, of: day)
        child.diaryEntries.append(sleep)

        let departure = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 16, minute: 5, second: 0, of: day)!,
            type: .departure,
            notes: "Departure and handover."
        )
        departure.child = child
        child.diaryEntries.append(departure)
    }
}
