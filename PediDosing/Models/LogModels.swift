//
//  LogModels.swift
//  PediDosing
//
//  Codable types for the per-call intervention log (Task 4.1).
//  A record copies the dose / volume / joules text exactly as the
//  guide displayed it, with the exact time of the tap — the app
//  records what was shown, it never computes a dose.
//

import Foundation

struct InterventionRecord: Codable, Equatable, Identifiable {
    let id: UUID
    let timestamp: Date
    let kind: Kind
    let colorName: String
    let medicationName: String?
    let doseText: String
    let volumeText: String?
    let joulesText: String?

    enum Kind: String, Codable {
        case medication
        case defibrillation
    }
}

struct CallLog: Codable, Equatable, Identifiable {
    let id: UUID
    let startedAt: Date
    var records: [InterventionRecord]
}
