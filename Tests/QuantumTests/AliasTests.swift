import Testing
import Quantum

@Suite("Aliases")
struct AliasTests {
    @Test func aliasesBuildTheSameGatesAsTheStandardNames() {
        let standard = Circuit(qubits: 2) {
            H(0)
            X(1)
            Z(0)
            S(1)
            CNOT(0, 1)
            CZ(1, 0)
        }
        let descriptive = Circuit(qubits: 2) {
            Superpose(0)
            BitFlip(1)
            PhaseFlip(0)
            QuarterPhase(1)
            ControlledFlip(0, 1)
            ControlledPhaseFlip(1, 0)
        }
        #expect(descriptive.gates == standard.gates)
        #expect(descriptive.qasm == standard.qasm)
    }
}
