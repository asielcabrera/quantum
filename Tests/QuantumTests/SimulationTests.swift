import Testing
import Quantum

@Suite("Simulation")
struct SimulationTests {
    @Test func initialStateIsAllZeros() {
        expectProbabilities(QuantumState(qubits: 2), [1, 0, 0, 0])
    }

    @Test func singleHadamardCreatesEqualSuperposition() {
        expectProbabilities(Circuit(qubits: 1) { H(0) }.run(), [0.5, 0.5])
    }

    @Test func twoHadamardsInterfereBackToZero() {
        let state = Circuit(qubits: 1) {
            H(0)
            H(0)
        }.run()
        expectProbabilities(state, [1, 0])
    }

    @Test func xFlipsTheTargetQubitOnly() {
        // Qubit 0 is the least significant bit: X(0) on |00⟩ gives |01⟩ (index 1).
        expectProbabilities(Circuit(qubits: 2) { X(0) }.run(), [0, 1, 0, 0])
    }

    @Test func zAndSOnlyChangePhase() {
        let withS = Circuit(qubits: 1) {
            X(0)
            S(0)
        }.run()
        #expect(abs(withS.amplitudes[1].re) < tolerance)
        #expect(abs(withS.amplitudes[1].im - 1) < tolerance)

        let withZ = Circuit(qubits: 1) {
            X(0)
            Z(0)
        }.run()
        #expect(abs(withZ.amplitudes[1].re + 1) < tolerance)
    }

    @Test func bellStateOnlyHas00And11() {
        expectProbabilities(bellCircuit.run(), [0.5, 0, 0, 0.5])
    }

    @Test func ghzStateOnlyHas000And111() {
        let state = Circuit(qubits: 3) {
            H(0)
            for q in 1..<3 { CNOT(0, q) }
        }.run()
        expectProbabilities(state, [0.5, 0, 0, 0, 0, 0, 0, 0.5])
    }

    @Test func czIsSymmetric() {
        let a = Circuit(qubits: 2) {
            H(0)
            H(1)
            CZ(0, 1)
        }.run()
        let b = Circuit(qubits: 2) {
            H(0)
            H(1)
            CZ(1, 0)
        }.run()
        #expect(a.amplitudes == b.amplitudes)
    }

    @Test(arguments: 0..<4)
    func groverFindsTheMarkedStateInOneIteration(target: Int) {
        let state = Circuit(qubits: 2) {
            H(0)
            H(1)
            Grover2.oracle(marking: target)
            Grover2.diffusion()
        }.run()
        var expected = [Double](repeating: 0, count: 4)
        expected[target] = 1
        expectProbabilities(state, expected)
    }
}
