/// A report in GitHub-flavored Markdown: a heading per section and a table per result,
/// ready to paste into a README, an issue or a notebook.
///
/// It is built only with the public tools (`amplitudeEntries`, `CountEntry`, `ReportFormat`,
/// `ReportOutput`), so it also works as a reference for writing your own `Report`.
public struct MarkdownReport: Report {
    public var output: ReportOutput

    public init(output: ReportOutput = .standardOutput) {
        self.output = output
    }

    public func section(_ title: String) {
        output.write("")
        output.write("## \(title)")
    }

    public func amplitudes(_ state: QuantumState) {
        output.write("")
        output.write("| State | Amplitude | Probability |")
        output.write("|:--|--:|--:|")
        for entry in state.amplitudeEntries() {
            let ket = escaped(ReportFormat.ket(entry.bits))
            output.write("| \(ket) | \(ReportFormat.complex(entry.amplitude)) | \(ReportFormat.number(entry.probability)) |")
        }
    }

    public func counts(_ counts: [String: Int]) {
        output.write("")
        output.write("| Outcome | Count | Frequency |")
        output.write("|:--|--:|--:|")
        for entry in CountEntry.entries(from: counts) {
            output.write("| \(entry.outcome) | \(entry.count) | \(ReportFormat.number(entry.frequency)) |")
        }
    }

    /// A `|` inside a cell would end it, so kets like `|01⟩` must be escaped.
    private func escaped(_ text: String) -> String {
        String(text.flatMap { $0 == "|" ? ["\\", "|"] : [$0] })
    }
}
