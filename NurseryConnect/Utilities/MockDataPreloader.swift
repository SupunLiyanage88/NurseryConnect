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
        
        // Create a child (Emma)
        let emma = Child(
            name: "Emma Johnson",
            dateOfBirth: Calendar.current.date(byAdding: .year, value: -3, to: Date())!,
            parentName: "Dantha Munaweera",
            profileImageName: "person.circle.fill"
        )
        modelContext.insert(emma)
        
        // Today's diary entries
        let now = Date()
        let calendar = Calendar.current
        
        // Arrival
        let arrival = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 8, minute: 30, second: 0, of: now)!,
            type: .arrival,
            notes: "Emma arrived happy and waved goodbye to Mum"
        )
        arrival.child = emma
        emma.diaryEntries.append(arrival)
        
        // Morning activity
        let activity = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 9, minute: 15, second: 0, of: now)!,
            type: .activity,
            notes: "Enjoyed painting at the art table. Made a beautiful flower picture."
        )
        activity.child = emma
        emma.diaryEntries.append(activity)
        
        // Morning snack
        let snack = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 10, minute: 0, second: 0, of: now)!,
            type: .meal,
            notes: "Morning snack time"
        )
        snack.child = emma
        snack.foodOffered = "Apple slices and rice cakes"
        snack.portionConsumed = .most
        emma.diaryEntries.append(snack)
        
        // Sleep
        let sleep = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 12, minute: 30, second: 0, of: now)!,
            type: .sleep,
            notes: "Slept well after lunch"
        )
        sleep.child = emma
        sleep.sleepStart = calendar.date(bySettingHour: 12, minute: 30, second: 0, of: now)
        sleep.sleepEnd = calendar.date(bySettingHour: 14, minute: 15, second: 0, of: now)
        emma.diaryEntries.append(sleep)
        
        // Lunch
        let lunch = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 12, minute: 0, second: 0, of: now)!,
            type: .meal,
            notes: "Lunch time"
        )
        lunch.child = emma
        lunch.foodOffered = "Chicken pasta with peas, followed by yoghurt"
        lunch.portionConsumed = .most
        emma.diaryEntries.append(lunch)
        
        // Nappy change
        let nappy = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 9, minute: 45, second: 0, of: now)!,
            type: .nappy,
            notes: "Regular nappy change"
        )
        nappy.child = emma
        nappy.nappyType = .wet
        nappy.nappyConcerns = "None"
        emma.diaryEntries.append(nappy)
        
        // Wellbeing check
        let wellbeing = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 11, minute: 0, second: 0, of: now)!,
            type: .wellbeing,
            notes: "Morning wellbeing check"
        )
        wellbeing.child = emma
        wellbeing.mood = .veryHappy
        emma.diaryEntries.append(wellbeing)
        
        // Incident from yesterday
        let yesterday = calendar.date(byAdding: .day, value: -1, to: now)!
        let incident = Incident(
            date: calendar.date(bySettingHour: 10, minute: 30, second: 0, of: yesterday)!,
            category: .minorAccident,
            incidentDescription: "Emma tripped while running in the playground. She fell on her hands and knees.",
            actionTaken: "Staff comforted Emma, cleaned minor graze on knee with water and applied a cold compress. Parent notified immediately.",
            witnesses: "Teaching Assistant (Maria)",
            location: "Outdoor playground"
        )
        incident.child = emma
        emma.incidents.append(incident)
        
        // Another older incident (already acknowledged)
        let lastWeek = calendar.date(byAdding: .day, value: -7, to: now)!
        let oldIncident = Incident(
            date: calendar.date(bySettingHour: 14, minute: 15, second: 0, of: lastWeek)!,
            category: .firstAid,
            incidentDescription: "Emma got a small splinter in her finger during woodwork activity.",
            actionTaken: "Splinter carefully removed with tweezers. Area cleaned and plaster applied.",
            witnesses: "Room Leader",
            location: "Creative area"
        )
        oldIncident.child = emma
        oldIncident.isAcknowledged = true
        oldIncident.acknowledgedDate = lastWeek
        emma.incidents.append(oldIncident)

        // Create another child (Liam)
        let liam = Child(
            name: "Liam Patel",
            dateOfBirth: calendar.date(byAdding: .year, value: -4, to: now)!,
            parentName: "Dantha Munaweera",
            profileImageName: "person.circle.fill"
        )
        modelContext.insert(liam)

        // Liam arrival
        let liamArrival = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 8, minute: 10, second: 0, of: now)!,
            type: .arrival,
            notes: "Liam arrived cheerful and joined the morning welcome circle."
        )
        liamArrival.child = liam
        liam.diaryEntries.append(liamArrival)

        // Liam breakfast
        let liamBreakfast = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 8, minute: 40, second: 0, of: now)!,
            type: .meal,
            notes: "Breakfast"
        )
        liamBreakfast.child = liam
        liamBreakfast.foodOffered = "Porridge with banana and water"
        liamBreakfast.portionConsumed = .all
        liam.diaryEntries.append(liamBreakfast)

        // Liam morning activity
        let liamActivity1 = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 9, minute: 30, second: 0, of: now)!,
            type: .activity,
            notes: "Outdoor play session. Liam practiced balancing on the beam and played a chasing game with friends."
        )
        liamActivity1.child = liam
        liam.diaryEntries.append(liamActivity1)

        // Liam wellbeing
        let liamWellbeing = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 10, minute: 15, second: 0, of: now)!,
            type: .wellbeing,
            notes: "Mid-morning check in"
        )
        liamWellbeing.child = liam
        liamWellbeing.mood = .happy
        liam.diaryEntries.append(liamWellbeing)

        // Liam snack
        let liamSnack = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 10, minute: 45, second: 0, of: now)!,
            type: .meal,
            notes: "Morning snack"
        )
        liamSnack.child = liam
        liamSnack.foodOffered = "Yogurt and blueberries"
        liamSnack.portionConsumed = .most
        liam.diaryEntries.append(liamSnack)

        // Liam nappy change
        let liamNappy = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 11, minute: 20, second: 0, of: now)!,
            type: .nappy,
            notes: "Toilet visit and change"
        )
        liamNappy.child = liam
        liamNappy.nappyType = .dry
        liamNappy.nappyConcerns = "None"
        liam.diaryEntries.append(liamNappy)

        // Liam lunch
        let liamLunch = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 12, minute: 5, second: 0, of: now)!,
            type: .meal,
            notes: "Lunch"
        )
        liamLunch.child = liam
        liamLunch.foodOffered = "Vegetable curry with rice, cucumber sticks"
        liamLunch.portionConsumed = .most
        liam.diaryEntries.append(liamLunch)

        // Liam sleep
        let liamSleep = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 12, minute: 45, second: 0, of: now)!,
            type: .sleep,
            notes: "Rested calmly in the quiet room."
        )
        liamSleep.child = liam
        liamSleep.sleepStart = calendar.date(bySettingHour: 12, minute: 45, second: 0, of: now)
        liamSleep.sleepEnd = calendar.date(bySettingHour: 13, minute: 35, second: 0, of: now)
        liam.diaryEntries.append(liamSleep)

        // Liam afternoon activity
        let liamActivity2 = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 14, minute: 20, second: 0, of: now)!,
            type: .activity,
            notes: "Story time and craft. Liam chose the dinosaur book and completed a paper collage."
        )
        liamActivity2.child = liam
        liam.diaryEntries.append(liamActivity2)

        // Liam departure
        let liamDeparture = DiaryEntry(
            timestamp: calendar.date(bySettingHour: 16, minute: 30, second: 0, of: now)!,
            type: .departure,
            notes: "Liam left with dad and waved goodbye to the group."
        )
        liamDeparture.child = liam
        liam.diaryEntries.append(liamDeparture)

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
