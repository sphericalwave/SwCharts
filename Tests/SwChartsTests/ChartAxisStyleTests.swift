import XCTest
@testable import SwCharts

final class ChartAxisStyleTests: XCTestCase {

    private let liters: (Double) -> String = { String(format: "%.1f L", $0) }
    private let us = Locale(identifier: "en_US")

    func testZeroHasNoLabel() {
        XCTAssertNil(ChartAxisStyle.tickLabel(0, valueLabel: liters, locale: us))
    }

    func testWholeTickDropsTrailingZero() {
        XCTAssertEqual(ChartAxisStyle.tickLabel(6, valueLabel: liters, locale: us), "6 L")
    }

    func testFractionalTickKeepsItsDecimals() {
        XCTAssertEqual(ChartAxisStyle.tickLabel(0.5, valueLabel: liters, locale: us), "0.5 L")
    }

    func testGroupedThousandsKeepTheirSeparator() {
        let grams: (Double) -> String = { $0.formatted(.number.precision(.fractionLength(2)).locale(Locale(identifier: "en_US"))) + " g" }
        XCTAssertEqual(ChartAxisStyle.tickLabel(1500, valueLabel: grams, locale: us), "1,500 g")
    }

    func testNegativeWholeTick() {
        XCTAssertEqual(ChartAxisStyle.tickLabel(-2000, valueLabel: { String(format: "%.1f", $0) }, locale: us), "-2000")
    }

    func testCommaDecimalLocale() {
        XCTAssertEqual(ChartAxisStyle.trimmingZeroDecimals("6,0 L", separator: ","), "6 L")
    }
}
