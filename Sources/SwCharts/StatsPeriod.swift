import SwiftUI

/// The house stats period: the standard D/W/M plus **All** — every month from
/// the oldest sample to now. Every app's period picker offers all four
/// (house standard 2026-12-06).
///
/// Kept separate from `ChartPeriod`, which apps switch over exhaustively.
/// Raw values for D/W/M match `ChartPeriod`'s, so a saved `@AppStorage`
/// choice carries over when a screen moves to `StatsPeriod`.
public enum StatsPeriod: String, CaseIterable, Identifiable, Equatable, Sendable {
    case day, week, month, all

    public var id: String { rawValue }

    /// Segmented-picker label: "D", "W", "M", "All".
    public var short: String { self == .all ? "All" : chartPeriod.short }

    /// The standard period this one buckets by (All buckets by month).
    public var chartPeriod: ChartPeriod {
        switch self {
        case .day: .day
        case .week: .week
        case .month, .all: .month
        }
    }

    public init(_ chartPeriod: ChartPeriod) {
        switch chartPeriod {
        case .day: self = .day
        case .week: self = .week
        case .month: self = .month
        }
    }

    /// Samples older than this aren't shown, so a chart can skip fetching
    /// them. Thirteen months covers the M window's partial oldest bucket.
    public func sampleCutoff(now: Date = Date()) -> Date {
        guard self != .all else { return .distantPast }
        return Calendar.current.date(byAdding: .month, value: -13, to: now) ?? .distantPast
    }

    /// All's window: every month from the oldest sample through now. Nil keeps
    /// the standard window.
    public func bucketCount(for samples: [DatedSample], now: Date = .now,
                            calendar: Calendar = PeriodBucketer.standardCalendar()) -> Int? {
        guard self == .all, let oldest = samples.map(\.date).min(), oldest < now else { return nil }
        let months = calendar.dateComponents(
            [.month],
            from: calendar.dateInterval(of: .month, for: oldest)?.start ?? oldest,
            to: calendar.dateInterval(of: .month, for: now)?.start ?? now
        ).month ?? 0
        return months + 1
    }

    /// "all time" for All, nil for the standard windows.
    public var windowLabel: String? { self == .all ? "all time" : nil }
}

extension PeriodChartView {
    /// `PeriodChartView` for a `StatsPeriod`, with All's window filled in.
    public init(
        title: String,
        samples: [DatedSample],
        period: StatsPeriod,
        aggregation: MetricAggregation,
        style: Style = .line,
        valueLabel: @escaping (Double) -> String = { $0.formatted(.number.precision(.fractionLength(0...1))) },
        goal: PeriodGoal? = nil,
        height: CGFloat = 160,
        bucketDetail: ((PeriodBucket) -> String?)? = nil,
        wholeNumbers: Bool = false,
        selectable: Bool = false
    ) {
        self.init(
            title: title,
            samples: samples,
            period: period.chartPeriod,
            aggregation: aggregation,
            style: style,
            valueLabel: valueLabel,
            goal: goal,
            height: height,
            bucketDetail: bucketDetail,
            wholeNumbers: wholeNumbers,
            selectable: selectable,
            bucketCount: period.bucketCount(for: samples),
            windowLabel: period.windowLabel
        )
    }
}

/// The D/W/M/All segmented control, the same overall width as `PeriodPicker`
/// so it still fits the nav bar's principal slot.
public struct StatsPeriodPicker: View {
    @Binding private var selection: StatsPeriod

    public init(selection: Binding<StatsPeriod>) {
        self._selection = selection
    }

    public var body: some View {
        Picker("Period", selection: $selection) {
            ForEach(StatsPeriod.allCases) { period in
                Text(period.short)
                    .accessibilityLabel(period == .all ? "All time" : period.rawValue.capitalized)
                    .tag(period)
            }
        }
        .pickerStyle(.segmented)
        .controlSize(.large)
        .frame(width: PeriodPicker.width)
    }
}

#if DEBUG
#Preview("StatsPeriodPicker") {
    StatsPeriodPicker(selection: .constant(.all))
        .padding()
}
#endif
