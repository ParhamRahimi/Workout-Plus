// SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0
// Copyright (c) 2026 Parham Rahimi
// See LICENSE and NOTICE for license terms and required attribution.

import Foundation

struct PlanValidationError: LocalizedError {
    let problems: [String]
    var errorDescription: String? { problems.joined(separator: "\n") }
}

nonisolated enum ImportLimits {
    static let planBytes = 2 * 1024 * 1024
    static let backupBytes = 32 * 1024 * 1024

    static func read(_ url: URL, maximum: Int) throws -> Data {
        let file = try FileHandle(forReadingFrom: url)
        defer { try? file.close() }
        // Read one byte beyond the bound, never the entire untrusted file.
        let data = try file.read(upToCount: maximum + 1) ?? Data()
        try check(data, maximum: maximum)
        return data
    }

    static func check(_ data: Data, maximum: Int) throws {
        guard data.count <= maximum else {
            throw PlanValidationError(problems: ["This file is too large (limit: \(maximum / 1024) KB)."])
        }
    }
}

nonisolated enum PlanValidator {
    static let allowedImageExtensions: Set<String> = ["jpg", "jpeg", "png", "webp", "heic", "gif"]
    static let maxImagesPerExercise = 8
    static let maxExercisesPerWorkout = 40
    static let maxWorkoutsPerPlan = 14

    static func validated(_ plan: Plan) throws -> Plan {
        var problems: [String] = []
        var clean = plan

        if clean.id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            problems.append("The plan needs a non-empty \"id\".")
        }
        if clean.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            problems.append("The plan needs a non-empty \"name\".")
        }
        if clean.workouts.isEmpty {
            problems.append("The plan has no workouts.")
        }
        if clean.workouts.count > maxWorkoutsPerPlan {
            problems.append("\(clean.workouts.count) workouts is more than this app supports (\(maxWorkoutsPerPlan)).")
        }

        let workoutIDs = Set(clean.workouts.map(\.id))
        if workoutIDs.count != clean.workouts.count {
            problems.append("Two workouts share the same \"id\". Workout ids must be unique within a plan.")
        }

        if clean.rotation.isEmpty {
            // Recoverable: train them in the order they're written.
            clean.rotation = clean.workouts.map(\.id)
        } else {
            let unknown = clean.rotation.filter { !workoutIDs.contains($0) }
            if !unknown.isEmpty {
                problems.append("The rotation names workout(s) that don't exist: \(unknown.joined(separator: ", ")).")
            }
        }

        if clean.daysPerWeek <= 0 || clean.daysPerWeek > 7 {
            clean.daysPerWeek = min(max(clean.rotation.count, 1), 7)
        }

        for (wIndex, workout) in clean.workouts.enumerated() {
            let where_ = workout.name.isEmpty ? "Workout \(wIndex + 1)" : workout.name

            if workout.id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                problems.append("\(where_) has no \"id\".")
            }
            if workout.exercises.isEmpty {
                problems.append("\(where_) has no exercises.")
            }
            if workout.exercises.count > maxExercisesPerWorkout {
                problems.append("\(where_) has \(workout.exercises.count) exercises, more than this app supports (\(maxExercisesPerWorkout)).")
            }

            var cleanExercises: [ExerciseTemplate] = []
            for exercise in workout.exercises {
                var e = exercise
                let name = e.name.trimmingCharacters(in: .whitespacesAndNewlines)

                if name.isEmpty {
                    problems.append("\(where_) has an exercise with no name.")
                }
                if e.sets <= 0 {
                    problems.append("\(where_) → \(name): \"sets\" is \(e.sets); it must be at least 1.")
                }
                if e.repRangeLow <= 0 || e.repRangeHigh <= 0 {
                    problems.append("\(where_) → \(name): rep range must be positive (got \(e.repRangeLow)–\(e.repRangeHigh)).")
                }
                if e.repRangeLow > e.repRangeHigh {
                    problems.append("\(where_) → \(name): \"repRangeLow\" (\(e.repRangeLow)) is above \"repRangeHigh\" (\(e.repRangeHigh)).")
                }
                if e.category.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    e.category = "Other"
                }
                if let rest = e.restSeconds, rest < 0 || rest > 1800 {
                    e.restSeconds = nil
                }

                let (kept, rejected) = filterImageURLs(e.imageURLs)
                if !rejected.isEmpty {
                    problems.append("\(where_) → \(name): \(rejected.count) image URL(s) rejected. Only https links ending in an image file are allowed, up to \(maxImagesPerExercise). First rejected: \(rejected[0])")
                }
                e.imageURLs = kept
                cleanExercises.append(e)
            }
            clean.workouts[wIndex] = Workout(id: workout.id,
                                             name: workout.name,
                                             focus: workout.focus,
                                             exercises: cleanExercises)
        }

        guard problems.isEmpty else { throw PlanValidationError(problems: problems) }
        return clean
    }

    static func filterImageURLs(_ raw: [String]) -> (kept: [String], rejected: [String]) {
        let kept = Array(raw.filter(isAllowedImageURL).prefix(maxImagesPerExercise))
        return (kept, raw.filter { !kept.contains($0) })
    }

    static func isAllowedImageURL(_ string: String) -> Bool {
        guard string.utf8.count <= 2048, let url = URL(string: string),
              url.scheme?.lowercased() == "https", let host = url.host()?.lowercased(),
              !host.isEmpty, url.user == nil, url.password == nil else { return false }
        if host == "localhost" || host.hasSuffix(".local") || host.hasSuffix(".localhost") { return false }
        if host.allSatisfy({ $0.isNumber || $0 == "." }) || host.contains(":") { return false }
        return allowedImageExtensions.contains(url.pathExtension.lowercased())
    }
}
