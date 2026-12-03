//
//  GuideModels.swift
//  PediDosing
//
//  Codable types for the dosing guide document (Task 1.1).
//  Dose and volume are display text copied verbatim from the verified
//  guide data — never numbers the app computes.
//

import Foundation

struct GuideDocument: Codable, Equatable {
    let guideVersion: String
    let guideDate: String
    let colors: [ColorBand]
    let medications: [Medication]
    let defib: [DefibSettings]
}

struct ColorBand: Codable, Equatable {
    let colorName: String
    let minWeightKg: Double
    let maxWeightKg: Double
    let representativeWeightKg: Double
}

struct Medication: Codable, Equatable {
    let name: String
    let indication: String
    let concentration: String
    let doses: [MedicationDose]
    let notes: String?
}

struct MedicationDose: Codable, Equatable {
    let colorName: String
    let doseText: String
    let volumeText: String?
    let isCardiacArrest: Bool
}

struct DefibSettings: Codable, Equatable {
    let colorName: String
    let firstShockText: String
    let subsequentShockText: String
}
