import Testing
import Quantum
@testable import QuantumDemo

@Suite("Formatting")
struct FormattingTests {
    @Test func numbersAreRoundedToThreeDecimals() {
        #expect(Report.number(0.70710678) == "0.707")
        #expect(Report.number(-0.0001) == "0")
    }

    @Test func complexNumbersAreFormatted() {
        #expect(Report.complex(Complex(0.5)) == "0.5")
        #expect(Report.complex(Complex(0, -1)) == "-1.0i")
        #expect(Report.complex(Complex(0.5, -0.5)) == "0.5-0.5i")
        #expect(Report.complex(Complex(0.5, 0.5)) == "0.5+0.5i")
    }

    @Test func amplitudesTableSkipsZeroAmplitudes() {
        let bell = Circuit(qubits: 2) {
            H(0)
            CNOT(0, 1)
        }.run()
        let table = Report.amplitudesTable(bell)
        #expect(table.columns == ["State", "Amplitude", "Probability"])
        #expect(table.rows.map { $0[0].formatted } == ["|00⟩", "|11⟩"])
    }

    @Test func countsTableUsesTotalFromCounts() {
        let table = Report.countsTable(["11": 25, "00": 75])
        #expect(table.columns == ["Outcome", "Count", "Frequency", "Histogram"])
        #expect(table.rows.map { $0[0].formatted } == ["00", "11"])
        #expect(table.rows.map { $0[2].formatted } == ["0.75", "0.25"])
        #expect(table.rows[0][3].formatted.count == 22) // 75 * 30 / 100
    }

    @Test func countsTableHandlesNoCounts() {
        #expect(Report.countsTable([:]).rows.isEmpty)
    }

    @Test func plainBackendDrawsAlignedBoxes() {
        let table = Table(columns: ["A", "N"], rows: [[.text("x"), .integer(10)], [.text("yy"), .integer(5)]])
        #expect(PlainBackend.render(table) == """
            ┌────┬────┐
            │ A  │ N  │
            ├────┼────┤
            │ x  │ 10 │
            │ yy │  5 │
            └────┴────┘
            """)
    }
}
