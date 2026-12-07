import Quantum

/// Prints states and measurement counts as tables.
enum Report {
    /// Maximum width, in characters, of a histogram bar.
    static let histogramWidth = 30

    static func section(_ title: String) {
        print("\n── \(title) " + String(repeating: "─", count: max(0, 50 - title.count)))
    }

    static func amplitudes(_ state: QuantumState) {
        print(TableRenderer.render(amplitudesTable(state)))
    }

    static func counts(_ counts: [String: Int]) {
        print(TableRenderer.render(countsTable(counts)))
    }

    /// One row per basis state with non-zero probability.
    static func amplitudesTable(_ state: QuantumState) -> Table {
        let rows: [[Cell]] = state.amplitudes.enumerated()
            .filter { $0.element.probability > 1e-12 }
            .map { i, amp in
                [
                    .text("|\(Bits.string(i, width: state.qubitCount))⟩"),
                    .text(complex(amp)),
                    .decimal(amp.probability),
                ]
            }
        return Table(columns: ["State", "Amplitude", "Probability"], rows: rows)
    }

    /// The total number of shots comes from the counts themselves, so it can never disagree.
    static func countsTable(_ counts: [String: Int]) -> Table {
        let total = counts.values.reduce(0, +)
        let rows: [[Cell]] = counts.sorted(by: { $0.key < $1.key }).map { bits, n in
            [
                .text(bits),
                .integer(n),
                .decimal(Double(n) / Double(total)),
                .text(String(repeating: "█", count: n * histogramWidth / total)),
            ]
        }
        return Table(columns: ["Outcome", "Count", "Frequency", "Histogram"], rows: rows)
    }

    static func number(_ x: Double) -> String {
        let rounded = (x * 1000).rounded() / 1000
        return rounded == 0 ? "0" : "\(rounded)"
    }

    static func complex(_ z: Complex) -> String {
        if abs(z.im) < 1e-12 { return number(z.re) }
        if abs(z.re) < 1e-12 { return "\(number(z.im))i" }
        return "\(number(z.re))\(z.im < 0 ? "" : "+")\(number(z.im))i"
    }
}
