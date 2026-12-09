/// Something that presents simulation results: a title, a state's amplitudes, measurement counts.
///
/// Built-in implementations: `BasicReport` (box tables with histograms) and `MarkdownReport`.
/// To write your own (CSV, JSON, a UI…), conform to this protocol and build it with the public tools:
///
/// - Data, already computed: `QuantumState.amplitudeEntries(threshold:)`, `CountEntry.entries(from:)`.
/// - Formatting: `ReportFormat.number`, `.complex`, `.ket`, `.bar`.
/// - Tables: `Table`, `Cell`, `TableRenderer.render(_:style:)`.
/// - Destination: `ReportOutput` (standard output, a `ReportBuffer`, or your own closure).
///
/// ```swift
/// struct BulletListReport: Report {
///     var output: ReportOutput = .standardOutput
///
///     func section(_ title: String) { output.write("# \(title)") }
///
///     func amplitudes(_ state: QuantumState) {
///         for entry in state.amplitudeEntries() {
///             output.write("- \(ReportFormat.ket(entry.bits)): \(ReportFormat.number(entry.probability))")
///         }
///     }
///
///     func counts(_ counts: [String: Int]) {
///         for entry in CountEntry.entries(from: counts) {
///             output.write("- \(entry.outcome): \(entry.count)")
///         }
///     }
/// }
/// ```
public protocol Report {
    /// Starts a new part of the report.
    func section(_ title: String)
    /// Presents the amplitudes of a state.
    func amplitudes(_ state: QuantumState)
    /// Presents measurement counts, as returned by `QuantumState.sample(shots:)`.
    func counts(_ counts: [String: Int])
}
