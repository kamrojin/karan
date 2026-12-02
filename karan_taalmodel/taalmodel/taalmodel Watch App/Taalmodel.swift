import Foundation
import WatchKit

enum BeatRole: String, Codable {
    case sam     // Beat 1: deep anchor pulse
    case tali    // Clap / accented beat
    case khali   // Wave / lighter hollow beat
    case normal  // Intermediate matra
}

struct TaalBeat: Identifiable {
    let id: Int
    let matraNumber: Int
    let vibhagNumber: Int
    let role: BeatRole
    let label: String

    var hapticType: WKHapticType {
        switch role {
        case .sam:
            return .notification
        case .tali:
            return .directionUp
        case .khali:
            return .click
        case .normal:
            return .stop
        }
    }
}

struct TaalCycle: Identifiable, Hashable {
    let id: String
    let name: String
    let totalBeats: Int
    let vibhagPattern: [Int]
    let khaliVibhagIndex: Int
    let defaultBPM: Double
    let description: String

    static func == (lhs: TaalCycle, rhs: TaalCycle) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    var beats: [TaalBeat] {
        var result: [TaalBeat] = []
        var currentMatra = 1

        for (vIndex, length) in vibhagPattern.enumerated() {
            for offset in 0..<length {
                let role: BeatRole
                let badge: String

                if currentMatra == 1 {
                    role = .sam
                    badge = "SAM (1)"
                } else if offset == 0 && vIndex == khaliVibhagIndex {
                    role = .khali
                    badge = "KHALI (\(currentMatra))"
                } else if offset == 0 {
                    role = .tali
                    badge = "TALI (\(currentMatra))"
                } else {
                    role = .normal
                    badge = "\(currentMatra)"
                }

                result.append(
                    TaalBeat(
                        id: currentMatra - 1,
                        matraNumber: currentMatra,
                        vibhagNumber: vIndex + 1,
                        role: role,
                        label: badge
                    )
                )
                currentMatra += 1
            }
        }
        return result
    }

    static let allTaals: [TaalCycle] = [
        TaalCycle(
            id: "teentaal",
            name: "Teentaal",
            totalBeats: 16,
            vibhagPattern: [4, 4, 4, 4],
            khaliVibhagIndex: 2,
            defaultBPM: 80,
            description: "16 beats in 4x4; Sam on 1, Tali on 5 & 13, Khali on 9."
        ),
        TaalCycle(
            id: "dadra",
            name: "Dadra",
            totalBeats: 6,
            vibhagPattern: [3, 3],
            khaliVibhagIndex: 1,
            defaultBPM: 90,
            description: "6 beats in 3+3; Sam on 1, Khali wave on 4."
        ),
        TaalCycle(
            id: "rupak",
            name: "Rupak",
            totalBeats: 7,
            vibhagPattern: [3, 2, 2],
            khaliVibhagIndex: 0,
            defaultBPM: 84,
            description: "7 beats in 3+2+2 asymmetric Laya cycle."
        )
    ]
}
