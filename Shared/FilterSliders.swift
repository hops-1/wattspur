import SwiftUI
import WattspurKit

/// The filter sliders of the tour and ride lists (B-399, B-401): length and ascent from … to, on the
/// Mac, iPad and iPhone.
struct FilterLimitControl: View {
    /// What the slider filters by.
    enum Value {
        case distance, ascent

        var title: String {
            switch self {
            case .distance: String(localized: "Length")
            case .ascent: String(localized: "Ascent")
            }
        }

        /// A position of the slider in words: whole kilometres or metres.
        func text(_ metres: Double) -> String {
            switch self {
            case .distance: "\((metres / 1000).formatted(.number.precision(.fractionLength(0)))) km"
            case .ascent: "\(metres.formatted(.number.precision(.fractionLength(0)))) m"
            }
        }
    }

    let value: Value
    let scale: SliderScale
    @Binding var limits: ValueLimits

    var body: some View {
        let positions = scale.positions(of: limits)
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(verbatim: value.title).font(.subheadline.weight(.semibold))
                Spacer(minLength: 12)
                Text(verbatim: "\(value.text(positions.low)) – \(value.text(positions.high))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            .accessibilityHidden(true)
            RangeSlider(scale: scale, limits: $limits, name: value.title, text: value.text)
        }
    }
}

/// The panel with the sliders, behind a button on the Mac: length, ascent where something has one,
/// further filters of the list, and “Reset”.
struct FilterSliderPanel<More: View>: View {
    let distanceScale: SliderScale
    /// `nil` where nothing in the list has an ascent.
    let ascentScale: SliderScale?
    @Binding var distance: ValueLimits
    @Binding var ascent: ValueLimits
    /// Whether “Reset” has something to take back.
    let isSet: Bool
    let reset: () -> Void
    @ViewBuilder var more: More

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            FilterLimitControl(value: .distance, scale: distanceScale, limits: $distance)
            if let ascentScale {
                FilterLimitControl(value: .ascent, scale: ascentScale, limits: $ascent)
            }
            more
            HStack {
                Spacer()
                Button("Reset", action: reset)
                    .disabled(!isSet)
            }
        }
        .padding(16)
        .frame(width: 300)
    }
}

/// A slider with two thumbs for “from … to”. Dragging moves the nearer thumb; with the keyboard the
/// arrow keys move the focused one. For VoiceOver each thumb is a slider of its own.
struct RangeSlider: View {
    let scale: SliderScale
    @Binding var limits: ValueLimits
    /// What it filters, for VoiceOver.
    let name: String
    let text: (Double) -> String

    private static let thumb: CGFloat = 22

    private enum End { case low, high }
    /// The thumb a drag moves, chosen when it starts.
    @State private var dragged: End?

    var body: some View {
        GeometryReader { geometry in
            let width = max(geometry.size.width - Self.thumb, 1)
            let positions = scale.positions(of: limits)
            let low = width * positions.low / scale.maximum
            let high = width * positions.high / scale.maximum
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.secondary.opacity(0.25))
                    .frame(height: 4)
                    .padding(.horizontal, Self.thumb / 2)
                Capsule()
                    .fill(Color.accentColor)
                    .frame(width: max(high - low, 0), height: 4)
                    .offset(x: low + Self.thumb / 2)
                thumbView(.low, at: low)
                thumbView(.high, at: high)
            }
            .frame(maxHeight: .infinity)
            .contentShape(.rect)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        let end = dragged ?? nearer(to: drag.startLocation.x - Self.thumb / 2, low: low, high: high,
                                                    movingRight: drag.translation.width > 0)
                        guard let end else { return }
                        dragged = end
                        move(end, to: scale.maximum * (drag.location.x - Self.thumb / 2) / width)
                    }
                    .onEnded { _ in dragged = nil }
            )
        }
        .frame(height: 28)
    }

    /// The thumb closer to a point; with both on one spot the direction of the drag decides, so
    /// `nil` until it moves.
    private func nearer(to x: CGFloat, low: CGFloat, high: CGFloat, movingRight: Bool) -> End? {
        if abs(x - low) < abs(x - high) { return .low }
        if abs(x - high) < abs(x - low) { return .high }
        if low < high { return movingRight ? .high : .low }
        if x != low { return x > low ? .high : .low }
        return movingRight ? .high : .low
    }

    private func move(_ end: End, to value: Double) {
        let positions = scale.positions(of: limits)
        switch end {
        case .low: limits = scale.limits(low: min(value, positions.high), high: positions.high)
        case .high: limits = scale.limits(low: positions.low, high: max(value, positions.low))
        }
    }

    private func step(_ end: End, by steps: Double) {
        let positions = scale.positions(of: limits)
        move(end, to: (end == .low ? positions.low : positions.high) + steps * scale.step)
    }

    private func thumbView(_ end: End, at x: CGFloat) -> some View {
        let positions = scale.positions(of: limits)
        return Circle()
            .fill(Color.white)
            .overlay(Circle().strokeBorder(Color.black.opacity(0.15), lineWidth: 0.5))
            .shadow(color: .black.opacity(0.2), radius: 2, y: 1)
            .frame(width: Self.thumb, height: Self.thumb)
            .focusable()
            .onKeyPress(.leftArrow) { step(end, by: -1); return .handled }
            .onKeyPress(.rightArrow) { step(end, by: 1); return .handled }
            // For VoiceOver each thumb is a slider of its own, with the value in words.
            .accessibilityRepresentation {
                Slider(value: Binding(get: { end == .low ? positions.low : positions.high },
                                      set: { move(end, to: $0) }),
                       in: 0...scale.maximum, step: scale.step) {
                    Text(verbatim: end == .low ? String(localized: "\(name), from") : String(localized: "\(name), to"))
                }
                .accessibilityValue(Text(verbatim: text(end == .low ? positions.low : positions.high)))
            }
            .offset(x: x)
    }
}
