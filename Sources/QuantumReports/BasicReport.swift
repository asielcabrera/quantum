/// The built-in report: a title line per section, and tables for amplitudes and counts,
/// with a histogram bar for each outcome.
public struct BasicReport: Report {
    public var output: ReportOutput
    /// Maximum width, in characters, of a histogram bar.
    public var histogramWidth: Int
    public var tableStyle: TableRenderer.Style

    public init(
        output: ReportOutput = .standardOutput,
        histogramWidth: Int = 30,
        tableStyle: TableRenderer.Style = .automatic
    ) {
        self.output = output
        self.histogramWidth = histogramWidth
        self.tableStyle = tableStyle
    }

    public func section(_ title: String) {
        output.write("\n── \(title) " + String(repeating: "─", count: max(0, 50 - title.count)))
    }

    public func amplitudes(_ state: QuantumState) {
        output.write(TableRenderer.render(amplitudesTable(state), style: tableStyle))
    }

    public func counts(_ counts: [String: Int]) {
        output.write(TableRenderer.render(countsTable(counts), style: tableStyle))
    }

    /// One row per basis state with non-zero probability.
    public func amplitudesTable(_ state: QuantumState) -> Table {
        let rows: [[Cell]] = state.amplitudeEntries().map { entry in
            [
                .text(ReportFormat.ket(entry.bits)),
                .text(ReportFormat.complex(entry.amplitude)),
                .decimal(entry.probability),
            ]
        }
        return Table(columns: ["State", "Amplitude", "Probability"], rows: rows)
    }

    /// One row per outcome, sorted, with its frequency and a histogram bar.
    public func countsTable(_ counts: [String: Int]) -> Table {
        let rows: [[Cell]] = CountEntry.entries(from: counts).map { entry in
            [
                .text(entry.outcome),
                .integer(entry.count),
                .decimal(entry.frequency),
                .text(ReportFormat.bar(fraction: entry.frequency, width: histogramWidth)),
            ]
        }
        return Table(columns: ["Outcome", "Count", "Frequency", "Histogram"], rows: rows)
    }
}
