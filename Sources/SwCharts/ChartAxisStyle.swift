import Foundation

/// The house axis rules, shared by `PeriodChartView` and any app chart built
/// straight on Swift Charts, so every stats chart reads the same:
///
/// - x labels sit centered under their gridline (`AxisValueLabel(anchor: .top)`
///   with a `.fixedSize()` label, so the newest isn't truncated at the edge);
/// - y labels on the trailing side, none at zero — the baseline gridline stays
///   and says zero on its own;
/// - whole ticks drop a trailing ".0": "2 L, 4 L, 6 L", not "2.0 L".
public enum ChartAxisStyle {

    /// The y-axis label for a tick at `value`, written with `valueLabel` (the
    /// header's formatter): nil at zero, and for a whole value without its
    /// trailing zero decimals ("6.0 L" → "6 L", "1,500.00 g" → "1,500 g").
    public static func tickLabel(_ value: Double, valueLabel: (Double) -> String,
                                 locale: Locale = .current) -> String? {
        guard value != 0 else { return nil }
        let text = valueLabel(value)
        guard value.rounded() == value else { return text }
        return trimmingZeroDecimals(text, separator: locale.decimalSeparator ?? ".")
    }

    /// `text` with a run of zero decimals after a digit removed: "6.0 L" →
    /// "6 L". Decimals that aren't all zero are kept.
    static func trimmingZeroDecimals(_ text: String, separator: String) -> String {
        let escaped = NSRegularExpression.escapedPattern(for: separator)
        guard let regex = try? NSRegularExpression(pattern: "(\\d)\(escaped)0+(?!\\d)") else { return text }
        let range = NSRange(text.startIndex..., in: text)
        return regex.stringByReplacingMatches(in: text, range: range, withTemplate: "$1")
    }
}
