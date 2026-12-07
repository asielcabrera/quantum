// Plain `import QuantumReports` (no `@testable`, no `import Quantum`): proves that the
// reporting tools are public and that QuantumReports re-exports the simulator.
import Testing
import QuantumReports

private let bell = Circuit(qubits: 2) {
    H(0)
    CNOT(0, 1)
}.run()

@Suite("BasicReport")
struct BasicReportTests {
    @Test func amplitudesTableSkipsZeroAmplitudes() {
        let table = BasicReport().amplitudesTable(bell)
        #expect(table.columns == ["State", "Amplitude", "Probability"])
        #expect(table.rows.map { $0[0].formatted } == ["|00⟩", "|11⟩"])
        #expect(table.rows.map { $0[1].formatted } == ["0.707", "0.707"])
    }

    @Test func countsTableUsesTotalFromCounts() {
        let table = BasicReport().countsTable(["11": 25, "00": 75])
        #expect(table.columns == ["Outcome", "Count", "Frequency", "Histogram"])
        #expect(table.rows.map { $0[0].formatted } == ["00", "11"])
        #expect(table.rows.map { $0[2].formatted } == ["0.75", "0.25"])
        #expect(table.rows[0][3].formatted.count == 22) // 0.75 * 30, rounded down
    }

    @Test func histogramWidthIsConfigurable() {
        let table = BasicReport(histogramWidth: 10).countsTable(["0": 1, "1": 1])
        #expect(table.rows.map { $0[3].formatted } == ["█████", "█████"])
    }

    @Test func countsTableHandlesNoCounts() {
        #expect(BasicReport().countsTable([:]).rows.isEmpty)
    }

    @Test func writesSectionsAndTablesToTheGivenOutput() {
        let buffer = ReportBuffer()
        let report = BasicReport(output: buffer.output, tableStyle: .plain)
        report.section("Bell")
        report.counts(["00": 1, "11": 3])
        #expect(buffer.text == """

            ── Bell ──────────────────────────────────────────────
            ┌─────────┬───────┬───────────┬────────────────────────┐
            │ Outcome │ Count │ Frequency │ Histogram              │
            ├─────────┼───────┼───────────┼────────────────────────┤
            │ 00      │     1 │      0.25 │ ███████                │
            │ 11      │     3 │      0.75 │ ██████████████████████ │
            └─────────┴───────┴───────────┴────────────────────────┘

            """)
    }
}
