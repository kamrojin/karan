import SwiftUI

struct ContentView: View {
    @StateObject private var engine = RhythmEngine()

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                HStack {
                    Text(engine.selectedTaal.name.uppercased())
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(.orange)

                    Spacer()

                    Text("\(Int(engine.bpm)) BPM • \(engine.layaLabel)")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(.cyan)
                }
                .padding(.horizontal, 4)

                ZStack {
                    MandalaCanvasView(
                        totalBeats: engine.selectedTaal.totalBeats,
                        activeIndex: engine.currentBeatIndex,
                        activeRole: engine.currentBeat.role,
                        hiddenForMemory: engine.blindfoldMemoryMode
                    )
                    .frame(width: 136, height: 136)

                    Text(engine.blindfoldMemoryMode ? "BLINDFOLD" : engine.currentBeat.label)
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.black.opacity(0.75), in: Capsule())
                        .foregroundStyle(.white)
                }
                .onTapGesture {
                    engine.registerWristTap()
                }
                .accessibilityLabel("Rhythm Mandala. \(engine.currentBeat.label). Tap to mark beat.")

                Text(engine.lastFeedback)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)

                Picker("Taal", selection: Binding(
                    get: { engine.selectedTaal },
                    set: { engine.selectTaal($0) }
                )) {
                    ForEach(TaalCycle.allTaals) { taal in
                        Text(taal.name).tag(taal)
                    }
                }
                .pickerStyle(.navigationLink)
                .font(.system(size: 12, weight: .semibold))

                HStack(spacing: 6) {
                    Button(action: { engine.togglePlayPause() }) {
                        Label(engine.isPlaying ? "Pause" : "Play",
                              systemImage: engine.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)

                    Button(action: { engine.toggleMemoryMode() }) {
                        Label(engine.blindfoldMemoryMode ? "Show" : "Memory",
                              systemImage: engine.blindfoldMemoryMode ? "eye.fill" : "eye.slash.fill")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .buttonStyle(.bordered)
                    .tint(.cyan)
                }

                Button(action: { engine.registerWristTap() }) {
                    Text("Tap Beat (\(engine.samAlignedTaps)/\(engine.userTapCount) Sam)")
                        .font(.system(size: 11, weight: .semibold))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(.mint)

                Text("Turn Digital Crown to adjust Laya")
                    .font(.system(size: 9))
                    .foregroundStyle(.secondary)
                    .padding(.top, 2)
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 4)
        }
        .focusable()
        .digitalCrownRotation(
            $engine.bpm,
            from: 45,
            through: 150,
            by: 1,
            sensitivity: .medium,
            isContinuous: false,
            isHapticFeedbackEnabled: true
        )
        .onChange(of: engine.bpm) { _, _ in
            if engine.isPlaying {
                engine.startTimer()
            }
        }
    }
}
