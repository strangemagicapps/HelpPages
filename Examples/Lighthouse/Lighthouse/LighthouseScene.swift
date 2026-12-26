import SwiftUI

/// A picture of the lighthouse at night. Its light turns at the speed of the
/// lamp.
///
/// If the person turned on Reduce Motion, the light shows but does not turn.
struct LighthouseScene: View {
    /// The size of the drawing. The view scales it to the available width.
    private static let size = CGSize(width: 480, height: 240)

    let lighthouse: Lighthouse

    @Environment(\.accessibilityReduceMotion) private var reducesMotion

    var body: some View {
        TimelineView(.animation(paused: reducesMotion || !lighthouse.isLampOn)) { timeline in
            // With no turn, the two beams point to the left and to the right.
            let turns = reducesMotion ? 0 : lighthouse.rotation.turns(at: timeline.date)
            Canvas { context, size in
                context.scaleBy(x: size.width / Self.size.width, y: size.height / Self.size.height)
                Self.drawSea(in: &context)
                Self.drawTower(in: &context, isLampOn: lighthouse.isLampOn)
                if lighthouse.isLampOn {
                    // The lamp shines through the two sides of the lens.
                    Self.drawBeam(in: &context, turns: turns)
                    Self.drawBeam(in: &context, turns: turns + 0.5)
                }
            }
        }
        .aspectRatio(Self.size.width / Self.size.height, contentMode: .fit)
        .clipShape(.rect(cornerRadius: 8))
        .accessibilityElement()
        .accessibilityAddTraits(.isImage)
        .accessibilityLabel(description)
    }

    private var description: Text {
        lighthouse.isLampOn
            ? Text("The lighthouse at night. The lamp turns \(Int(lighthouse.turnsPerMinute)) times each minute.")
            : Text("The lighthouse at night. The lamp is off.")
    }
}

// MARK: - The drawing

extension LighthouseScene {
    private static let lamp = CGPoint(x: 240, y: 62)
    private static let red = Color(red: 0.78, green: 0.20, blue: 0.18)
    private static let cream = Color(red: 0.96, green: 0.95, blue: 0.92)
    private static let iron = Color(red: 0.17, green: 0.17, blue: 0.20)
    private static let light = Color(red: 1, green: 0.93, blue: 0.62)

    private static func drawSea(in context: inout GraphicsContext) {
        let sky = CGRect(origin: .zero, size: size)
        let sea = CGRect(x: 0, y: 204, width: size.width, height: 36)
        let rock = CGRect(x: 150, y: 190, width: 180, height: 40)
        context.fill(Path(sky), with: .color(Color(red: 0.11, green: 0.19, blue: 0.33)))
        context.fill(Path(sea), with: .color(Color(red: 0.08, green: 0.33, blue: 0.41)))
        context.fill(Path(ellipseIn: rock), with: .color(Color(red: 0.29, green: 0.29, blue: 0.32)))
    }

    private static func drawTower(in context: inout GraphicsContext, isLampOn: Bool) {
        for (index, top) in stride(from: 84.0, to: 204, by: 24).enumerated() {
            let color = index.isMultiple(of: 2) ? cream : red
            context.fill(towerBand(from: top, to: top + 24), with: .color(color))
        }

        let gallery = CGRect(x: 216, y: 79, width: 48, height: 6)
        let glass = CGRect(x: 227, y: 46, width: 26, height: 33)
        context.fill(Path(gallery), with: .color(iron))
        context.fill(Path(glass), with: .color(isLampOn ? light : iron.mix(with: .white, by: 0.2)))
        for x in [227.0, 239.25, 251.5] {
            context.fill(Path(CGRect(x: x, y: 46, width: 1.5, height: 33)), with: .color(iron))
        }

        let roof = Path { path in
            path.addLines([CGPoint(x: 221, y: 46), CGPoint(x: 240, y: 28), CGPoint(x: 259, y: 46)])
            path.closeSubpath()
        }
        context.fill(roof, with: .color(red))
    }

    /// A part of the tower. The tower is wider at its base.
    private static func towerBand(from top: Double, to bottom: Double) -> Path {
        func halfWidth(at y: Double) -> Double { 18 + (y - 84) * 0.12 }
        return Path { path in
            path.addLines([
                CGPoint(x: lamp.x - halfWidth(at: top), y: top),
                CGPoint(x: lamp.x + halfWidth(at: top), y: top),
                CGPoint(x: lamp.x + halfWidth(at: bottom), y: bottom),
                CGPoint(x: lamp.x - halfWidth(at: bottom), y: bottom),
            ])
            path.closeSubpath()
        }
    }

    /// Draws a beam as a person on a ship sees it. The beam is long when it
    /// points to the side. It is a bright flash when it points to the ship.
    private static func drawBeam(in context: inout GraphicsContext, turns: Double) {
        let angle = turns * 2 * .pi
        let sideways = cos(angle)
        let towardsShip = max(0, sin(angle))

        let end = lamp.x + sideways * 300
        let halfWidth = 22 + towardsShip * 20
        let beam = Path { path in
            path.addLines([
                CGPoint(x: lamp.x, y: lamp.y - 4),
                CGPoint(x: end, y: lamp.y - halfWidth),
                CGPoint(x: end, y: lamp.y + halfWidth),
                CGPoint(x: lamp.x, y: lamp.y + 4),
            ])
            path.closeSubpath()
        }
        let brightness = 0.6 * min(1, abs(sideways) * 2)
        context.fill(beam, with: .linearGradient(
            Gradient(colors: [light.opacity(brightness), light.opacity(0)]),
            startPoint: lamp,
            endPoint: CGPoint(x: end, y: lamp.y)
        ))

        let flash = pow(towardsShip, 8)
        let radius = 12 + flash * 60
        let glow = CGRect(x: lamp.x - radius, y: lamp.y - radius, width: radius * 2, height: radius * 2)
        context.fill(Path(ellipseIn: glow), with: .radialGradient(
            Gradient(colors: [.white.opacity(0.4 + flash * 0.5), light.opacity(0)]),
            center: lamp,
            startRadius: 0,
            endRadius: radius
        ))
    }
}

#Preview {
    LighthouseScene(lighthouse: Lighthouse())
        .padding()
        .frame(width: 480)
}
