import SwiftUI

struct RotaryKnob: View {
    let label: String
    let value: Float // 0...1
    let accent: Color
    let size: CGFloat
    let onChange: (Float) -> Void

    @State private var dragStartValue: Float?

    init(label: String, value: Float, accent: Color = CowRackColors.turquoise, size: CGFloat = 42, onChange: @escaping (Float) -> Void) {
        self.label = label
        self.value = value
        self.accent = accent
        self.size = size
        self.onChange = onChange
    }

    var body: some View {
        VStack(spacing: 3) {
            ZStack {
                Circle()
                    .trim(from: 0.125, to: 0.875)
                    .stroke(CowRackColors.borderHairline, style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
                    .rotationEffect(.degrees(90))
                    .frame(width: size, height: size)

                Circle()
                    .trim(from: 0.125, to: 0.125 + CGFloat(value) * 0.75)
                    .stroke(accent, style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
                    .rotationEffect(.degrees(90))
                    .frame(width: size, height: size)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color(hex: 0x2A303E), Color(hex: 0x13161D)],
                            center: .topLeading,
                            startRadius: 2,
                            endRadius: size * 0.55
                        )
                    )
                    .frame(width: size - 9, height: size - 9)
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )

                Rectangle()
                    .fill(accent)
                    .frame(width: 2.2, height: size * 0.24)
                    .offset(y: -size * 0.16)
                    .rotationEffect(.degrees(-135 + Double(value) * 270))
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        if dragStartValue == nil {
                            dragStartValue = value
                        }
                        let base = dragStartValue ?? value
                        let delta = Float(-gesture.translation.height / 140.0)
                        let next = min(1.0, max(0.0, base + delta))
                        onChange(next)
                    }
                    .onEnded { _ in
                        dragStartValue = nil
                    }
            )

            Text(label)
                .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                .foregroundColor(CowRackColors.textSecondary)
                .lineLimit(1)

            Text("\(Int(round(value * 100)))%")
                .font(.system(size: 8, weight: .medium, design: .monospaced))
                .foregroundColor(CowRackColors.textMuted)
        }
    }
}
