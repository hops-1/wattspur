import SwiftUI
import WattspurCore

/// A pill that opens a slider “from … to” (B-399, B-401), in the filter bars of the tours and the
/// rides; set, it shows the two values.
struct SliderPill: View {
    let value: FilterLimitControl.Value
    let scale: SliderScale
    @Binding var limits: ValueLimits
    @State private var open = false
    /// The limits when the slider opened: the pill keeps that look until it closes, so the popover
    /// does not move under the finger.
    @State private var limitsAtOpening = ValueLimits()

    var body: some View {
        let shown = open ? limitsAtOpening : limits
        let positions = scale.positions(of: shown)
        let range = "\(value.text(positions.low)) – \(value.text(positions.high))"
        Button {
            limitsAtOpening = limits
            open = true
        } label: {
            FilterChip(verbatim: shown.isSet ? range : value.title, active: shown.isSet)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: value.title))
        .accessibilityValue(Text(verbatim: shown.isSet ? range : ""))
        .popover(isPresented: $open) {
            VStack(alignment: .trailing, spacing: 12) {
                FilterLimitControl(value: value, scale: scale, limits: $limits)
                Button("Reset") { limits = ValueLimits() }
                    .disabled(!limits.isSet)
            }
            .padding(16)
            .frame(width: 300)
            .presentationCompactAdaptation(.popover)
        }
    }
}
