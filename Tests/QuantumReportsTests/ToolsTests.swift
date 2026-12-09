import Testing
import QuantumReports

@Suite("Formatting")
struct FormattingTests {
    @Test func numbersAreRoundedToThreeDecimals() {
        #expect(ReportFormat.number(0.70710678) == "0.707")
        #expect(ReportFormat.number(-0.0001) == "0")
    }

    @Test func complexNumbersAreFormatted() {
        #expect(ReportFormat.complex(Complex(0.5)) == "0.5")
        #expect(ReportFormat.complex(Complex(0, -1)) == "-1.0i")
        #expect(ReportFormat.complex(Complex(0.5, -0.5)) == "0.5-0.5i")
        #expect(ReportFormat.complex(Complex(0.5, 0.5)) == "0.5+0.5i")
    }

    @Test func ketWrapsBits() {
        #expect(ReportFormat.ket("01") == "|01⟩")
    }

    @Test func barScalesTheFractionToTheWidth() {
        #expect(ReportFormat.bar(fraction: 0.5, width: 10) == "█████")
        #expect(ReportFormat.bar(fraction: 0.7, width: 10) == "███████")
        #expect(ReportFormat.bar(fraction: 0, width: 10) == "")
    }
}

@Suite("Report data")
struct ReportDataTests {
    @Test func amplitudeEntriesListNonZeroStatesInOrder() {
        let state = Circuit(qubits: 2) {
            H(0)
            CNOT(0, 1)
        }.run()
        let entries = state.amplitudeEntries()
        #expect(entries.map(\.index) == [0, 3])
        #expect(entries.map(\.bits) == ["00", "11"])
        #expect(entries.allSatisfy { abs($0.probability - 0.5) < 1e-9 })
    }

    @Test func amplitudeEntriesCanIncludeZeroStates() {
        let entries = QuantumState(qubits: 2).amplitudeEntries(threshold: -1)
        #expect(entries.map(\.bits) == ["00", "01", "10", "11"])
    }

    @Test func countEntriesAreSortedWithFrequencies() {
        let entries = CountEntry.entries(from: ["11": 1, "00": 3])
        #expect(entries == [
            CountEntry(outcome: "00", count: 3, frequency: 0.75),
            CountEntry(outcome: "11", count: 1, frequency: 0.25),
        ])
    }

    @Test func countEntriesOfNoCountsAreEmpty() {
        #expect(CountEntry.entries(from: [:]).isEmpty)
    }
}

@Suite("Tables")
struct TableTests {
    @Test func plainStyleDrawsAlignedBoxes() {
        let table = Table(columns: ["A", "N"], rows: [[.text("x"), .integer(10)], [.text("yy"), .integer(5)]])
        #expect(TableRenderer.render(table, style: .plain) == """
            ┌────┬────┐
            │ A  │ N  │
            ├────┼────┤
            │ x  │ 10 │
            │ yy │  5 │
            └────┴────┘
            """)
    }
}

@Suite("Output")
struct OutputTests {
    @Test func bufferCollectsOneLinePerWrite() {
        let buffer = ReportBuffer()
        buffer.output.write("a")
        buffer.output.write("b")
        #expect(buffer.text == "a\nb\n")
    }

    @Test func customOutputReceivesEveryWrite() {
        var received: [String] = []
        let output = ReportOutput { received.append($0) }
        output.write("hello")
        #expect(received == ["hello"])
    }
}
