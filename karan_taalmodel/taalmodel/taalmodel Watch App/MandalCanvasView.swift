import SwiftUI

struct MandalaCanvasView: View {
    let totalBeats: Int
    let activeIndex: Int
    let activeRole: BeatRole
    let hiddenForMemory: Bool

    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let maxRadius = min(size.width, size.height) * 0.44

            let outerPath = Path { path in
                path.addEllipse(in: CGRect(
                    x: center.x - maxRadius,
                    y: center.y - maxRadius,
                    width: maxRadius * 2,
                    height: maxRadius * 2
                ))
            }
            context.stroke(outerPath, with: .color(.white.opacity(0.14)), lineWidth: 1)

            guard !hiddenForMemory, totalBeats > 0 else {
                let coreRadius: CGFloat = hiddenForMemory ? 10 : 6
                let coreColor: Color = activeRole == .sam ? .orange : .cyan.opacity(0.45)
                let coreRect = CGRect(
                    x: center.x - coreRadius,
                    y: center.y - coreRadius,
                    width: coreRadius * 2,
                    height: coreRadius * 2
                )
                context.fill(Path(ellipseIn: coreRect), with: .color(coreColor))
                return
            }

            for i in 0..<totalBeats {
                let angle = (Double(i) / Double(totalBeats)) * (.pi * 2) - (.pi / 2)
                let isCurrent = (i == activeIndex)
                let isSam = (i == 0)

                let petalLength = isCurrent ? maxRadius * 0.92 : (isSam ? maxRadius * 0.72 : maxRadius * 0.56)
                let petalWidth: CGFloat = isCurrent ? 9 : (isSam ? 7 : 4.5)

                let endPoint = CGPoint(
                    x: center.x + cos(angle) * petalLength,
                    y: center.y + sin(angle) * petalLength
                )

                var line = Path()
                line.move(to: center)
                line.addLine(to: endPoint)

                let strokeColor: Color
                if isCurrent {
                    switch activeRole {
                    case .sam:
                        strokeColor = .orange
                    case .tali:
                        strokeColor = .yellow
                    case .khali:
                        strokeColor = .mint
                    case .normal:
                        strokeColor = .cyan
                    }
                } else if isSam {
                    strokeColor = .orange.opacity(0.4)
                } else {
                    strokeColor = .white.opacity(0.18)
                }

                context.stroke(
                    line,
                    with: .color(strokeColor),
                    style: StrokeStyle(lineWidth: petalWidth, lineCap: .round)
                )

                let dotRadius: CGFloat = isCurrent ? 5.5 : (isSam ? 4.0 : 2.5)
                let dotRect = CGRect(
                    x: endPoint.x - dotRadius,
                    y: endPoint.y - dotRadius,
                    width: dotRadius * 2,
                    height: dotRadius * 2
                )
                context.fill(Path(ellipseIn: dotRect), with: .color(strokeColor))
            }

            let centerRadius: CGFloat = activeRole == .sam ? 13 : 8
            let centerColor: Color = activeRole == .sam ? .orange : .white.opacity(0.85)
            context.fill(
                Path(ellipseIn: CGRect(
                    x: center.x - centerRadius,
                    y: center.y - centerRadius,
                    width: centerRadius * 2,
                    height: centerRadius * 2
                )),
                with: .color(centerColor)
            )
        }
        .animation(.easeOut(duration: 0.12), value: activeIndex)
    }
}
