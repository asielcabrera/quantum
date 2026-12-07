// Example program for the `Quantum` library.
//
// Run:  swift run QuantumDemo
//
// Bit convention: qubit 0 is the least significant bit and is written
// on the right ("q1q0"), as in Qiskit.

import Quantum

@main
struct Demo {
    static func main() {
        print("Tables rendered with: \(TableRenderer.backendName)")

        // 1. Interference: one H creates superposition; a second H undoes it,
        //    because the |1⟩ amplitudes cancel out (+0.5 − 0.5 = 0).
        Report.section("1. One H: superposition")
        Report.amplitudes(Circuit(qubits: 1) { H(0) }.run())

        Report.section("2. Two H: interference, back to |0⟩")
        Report.amplitudes(Circuit(qubits: 1) {
            H(0)
            H(0)
        }.run())

        // 3. Bell state: two entangled qubits. Only 00 or 11 can come out.
        let bell = Circuit(qubits: 2) {
            H(0)
            CNOT(0, 1)
        }
        Report.section("3. Bell state: amplitudes")
        Report.amplitudes(bell.run())

        Report.section("4. Bell state: 1000 shots (ideal simulator)")
        Report.counts(bell.run().sample(shots: 1000))

        Report.section("5. Bell state: 1000 shots with 3% readout noise")
        Report.counts(bell.run().sample(shots: 1000, readoutError: 0.03))

        // 6. GHZ: 3-qubit entanglement, using a loop inside the DSL.
        let ghz = Circuit(qubits: 3) {
            H(0)
            for q in 1..<3 {
                CNOT(0, q)
            }
        }
        Report.section("6. 3-qubit GHZ: only 000 or 111")
        Report.counts(ghz.run().sample(shots: 1000))

        // 7. Grover over 4 items: finds the marked one in a single iteration.
        //    The − sign in the result is a "global phase": it changes no probability.
        let target = 2   // searching for |10⟩
        let grover = Circuit(qubits: 2) {
            H(0)
            H(1)
            Grover2.oracle(marking: target)
            Grover2.diffusion()
        }
        Report.section("7. Grover searching for |\(Bits.string(target, width: 2))⟩")
        Report.amplitudes(grover.run())
        Report.counts(grover.run().sample(shots: 1000))

        // 8. Export to OpenQASM to run it on real hardware (e.g. IBM Quantum).
        Report.section("8. OpenQASM 3 for the Grover circuit")
        print(grover.qasm)
    }
}
