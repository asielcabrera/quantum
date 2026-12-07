import Testing
import QuantumReports

/// A report written from scratch, only with the public tools: this is what a user of the
/// library would do to get Markdown instead of box tables.
struct MarkdownReport: Report {
    let output: ReportOutput

    func section(_ title: String) {
        output.write("## \(title)")
    }

    func amplitudes(_ state: QuantumState) {
        output.write("| State | Probability |")
        output.write("|---|---|")
        for entry in state.amplitudeEntries() {
            output.write("| \(ReportFormat.ket(entry.bits)) | \(ReportFormat.number(entry.probability)) |")
        }
    }

    func counts(_ counts: [String: Int]) {
        for entry in CountEntry.entries(from: counts) {
            output.write("- \(entry.outcome): \(entry.count)")
        }
    }
}

/// Generic code that works with any report.
private func describeBell(with report: some Report) {
    let bell = Circuit(qubits: 2) {
        H(0)
        CNOT(0, 1)
    }
    report.section("Bell")
    report.amplitudes(bell.run())
    report.counts(["00": 2, "11": 1])
}

@Suite("Custom reports")
struct CustomReportTests {
    @Test func reportBuiltFromScratchWorksThroughTheProtocol() {
        let buffer = ReportBuffer()
        describeBell(with: MarkdownReport(output: buffer.output))
        #expect(buffer.text == """
            ## Bell
            | State | Probability |
            |---|---|
            | |00⟩ | 0.5 |
            | |11⟩ | 0.5 |
            - 00: 2
            - 11: 1

            """)
    }
}
