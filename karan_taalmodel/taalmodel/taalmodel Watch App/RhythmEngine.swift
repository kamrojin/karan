import Foundation
import WatchKit
import Combine

final class RhythmEngine: ObservableObject {
    @Published var selectedTaal: TaalCycle = TaalCycle.allTaals[0] {
        didSet {
            resetCycle()
        }
    }
    @Published var bpm: Double = 80
    @Published var isPlaying: Bool = true
    @Published var blindfoldMemoryMode: Bool = false
    @Published var currentBeatIndex: Int = 0
    @Published var userTapCount: Int = 0
    @Published var samAlignedTaps: Int = 0
    @Published var lastFeedback: String = "Feel Sam on Beat 1"

    private var timer: Timer?

    var currentBeat: TaalBeat {
        let list = selectedTaal.beats
        guard !list.isEmpty else {
            return TaalBeat(id: 0, matraNumber: 1, vibhagNumber: 1, role: .sam, label: "SAM (1)")
        }
        let safeIndex = max(0, min(currentBeatIndex, list.count - 1))
        return list[safeIndex]
    }

    var layaLabel: String {
        switch bpm {
        case ..<70:
            return "Vilambit"
        case 70..<105:
            return "Madhya"
        default:
            return "Drut"
        }
    }

    init() {
        self.bpm = selectedTaal.defaultBPM
        startTimer()
    }

    deinit {
        stopTimer()
    }

    func selectTaal(_ taal: TaalCycle) {
        selectedTaal = taal
        bpm = taal.defaultBPM
        lastFeedback = "\(taal.name) • \(taal.totalBeats) Matras"
    }

    func togglePlayPause() {
        isPlaying.toggle()
        if isPlaying {
            startTimer()
        } else {
            stopTimer()
        }
    }

    func toggleMemoryMode() {
        blindfoldMemoryMode.toggle()
        userTapCount = 0
        samAlignedTaps = 0
        lastFeedback = blindfoldMemoryMode
            ? "Memory Mode: Tap on Sam (Beat 1)"
            : "Visual + Haptic Mode Active"
    }

    func registerWristTap() {
        userTapCount += 1
        let beat = currentBeat
        if beat.role == .sam {
            samAlignedTaps += 1
            WKInterfaceDevice.current().play(.success)
            lastFeedback = "Sam Locked! (\(samAlignedTaps)/\(userTapCount))"
        } else {
            WKInterfaceDevice.current().play(.click)
            lastFeedback = "Tapped on Matra \(beat.matraNumber)"
        }
    }

    func resetCycle() {
        currentBeatIndex = 0
        triggerHaptic(for: currentBeat)
        if isPlaying {
            startTimer()
        }
    }

    func startTimer() {
        stopTimer()
        let clampedBPM = max(40.0, min(160.0, bpm))
        let beatInterval = 60.0 / clampedBPM

        timer = Timer.scheduledTimer(withTimeInterval: beatInterval, repeats: true) { [weak self] _ in
            guard let self = self, self.isPlaying else { return }
            self.advanceBeat()
        }
        if let timer = timer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func advanceBeat() {
        let count = max(1, selectedTaal.beats.count)
        currentBeatIndex = (currentBeatIndex + 1) % count
        triggerHaptic(for: currentBeat)
    }

    private func triggerHaptic(for beat: TaalBeat) {
        WKInterfaceDevice.current().play(beat.hapticType)
    }
}
