import Testing
import QuantumReports

@Suite("MarkdownReport")
struct MarkdownReportTests {
    @Test func writesHeadingsAndMarkdownTables() {
        let buffer = ReportBuffer()
        let report = MarkdownReport(output: buffer.output)
        let bell = Circuit(qubits: 2) {
            H(0)
            CNOT(0, 1)
        }
        report.section("Bell")
        report.amplitudes(bell.run())
        report.counts(["11": 1, "00": 3])
        #expect(buffer.text == """

            ## Bell

            | State | Amplitude | Probability |
            |:--|--:|--:|
            | \\|00⟩ | 0.707 | 0.5 |
            | \\|11⟩ | 0.707 | 0.5 |

            | Outcome | Count | Frequency |
            |:--|--:|--:|
            | 00 | 3 | 0.75 |
            | 11 | 1 | 0.25 |

            """)
    }
}
