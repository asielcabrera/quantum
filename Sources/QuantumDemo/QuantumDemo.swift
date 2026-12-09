// Example program for the `Quantum` and `QuantumReports` libraries.
//
// Run:  swift run QuantumDemo
//
// Bit convention: qubit 0 is the least significant bit and is written
// on the right ("q1q0"), as in Qiskit.

import QuantumReports

@main
struct Demo {
    static func main() {
        print("Tables rendered with: \(TableRenderer.backendName)")
        // Any `Report` works here; swap in your own to change the output format.
        let report: some Report = BasicReport()

        // 1. Interference: one H creates superposition; a second H undoes it,
        //    because the |1⟩ amplitudes cancel out (+0.5 − 0.5 = 0).
        report.section("1. One H: superposition")
        report.amplitudes(Circuit(qubits: 1) { H(0) }.run())

        report.section("2. Two H: interference, back to |0⟩")
        report.amplitudes(Circuit(qubits: 1) {
            H(0)
            H(0)
        }.run())

        // 3. Bell state: two entangled qubits. Only 00 or 11 can come out.
        let bell = Circuit(qubits: 2) {
            H(0)
            CNOT(0, 1)
        }
        report.section("3. Bell state: amplitudes")
        report.amplitudes(bell.run())

        report.section("4. Bell state: 1000 shots (ideal simulator)")
        report.counts(bell.run().sample(shots: 1000))

        report.section("5. Bell state: 1000 shots with 3% readout noise")
        report.counts(bell.run().sample(shots: 1000, readoutError: 0.03))

        // 6. GHZ: 3-qubit entanglement, using a loop inside the DSL.
        let ghz = Circuit(qubits: 3) {
            H(0)
            for q in 1..<3 {
                CNOT(0, q)
            }
        }
        report.section("6. 3-qubit GHZ: only 000 or 111")
        report.counts(ghz.run().sample(shots: 1000))

        // 7. Grover over 4 items: finds the marked one in a single iteration.
        //    The − sign in the result is a "global phase": it changes no probability.
        let target = 2   // searching for |10⟩
        let grover = Circuit(qubits: 2) {
            H(0)
            H(1)
            Grover2.oracle(marking: target)
            Grover2.diffusion()
        }
        report.section("7. Grover searching for |\(Bits.string(target, width: 2))⟩")
        report.amplitudes(grover.run())
        report.counts(grover.run().sample(shots: 1000))

        // 8. Export to OpenQASM to run it on real hardware (e.g. IBM Quantum).
        report.section("8. OpenQASM 3 for the Grover circuit")
        print(grover.qasm)

        // 9. The same Bell results through another report: same calls, different format.
        report.section("9. Bell state as Markdown (MarkdownReport)")
        let markdown: some Report = MarkdownReport()
        markdown.section("Bell state")
        markdown.amplitudes(bell.run())
        markdown.counts(bell.run().sample(shots: 1000))
    }
}
