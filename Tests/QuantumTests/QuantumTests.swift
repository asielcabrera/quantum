// Plain `import` (no `@testable`): these tests only use the library's public API.
import Testing
import Quantum

// MARK: - Helpers

/// Deterministic generator (SplitMix64) so sampling tests are reproducible.
struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

private let tolerance = 1e-9

private func expectProbabilities(_ state: QuantumState, _ expected: [Double]) {
    #expect(state.probabilities.count == expected.count)
    for (actual, wanted) in zip(state.probabilities, expected) {
        #expect(abs(actual - wanted) < tolerance, "got \(state.probabilities), expected \(expected)")
    }
}

// MARK: - Simulation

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
        let state = Circuit(qubits: 2) {
            H(0)
            CNOT(0, 1)
        }.run()
        expectProbabilities(state, [0.5, 0, 0, 0.5])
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

// MARK: - Descriptive aliases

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

// MARK: - Validation

@Suite("Validation")
struct ValidationTests {
    @Test func targetOutOfRangeIsRejected() async {
        await #expect(processExitsWith: .failure) {
            _ = Circuit(qubits: 2) { H(5) }
        }
    }

    @Test func negativeQubitIsRejected() async {
        await #expect(processExitsWith: .failure) {
            _ = Circuit(qubits: 2) { X(-1) }
        }
    }

    @Test func controlOutOfRangeIsRejected() async {
        await #expect(processExitsWith: .failure) {
            _ = Circuit(qubits: 2) { CNOT(3, 0) }
        }
    }

    @Test func controlEqualToTargetIsRejected() async {
        await #expect(processExitsWith: .failure) {
            _ = Circuit(qubits: 2) { CNOT(0, 0) }
        }
    }

    @Test func zeroQubitsIsRejected() async {
        await #expect(processExitsWith: .failure) {
            _ = QuantumState(qubits: 0)
        }
    }

    @Test func invalidGateAppliedDirectlyIsRejected() async {
        await #expect(processExitsWith: .failure) {
            var state = QuantumState(qubits: 1)
            state.apply(.single(name: "x", matrix: Matrices.x, target: 1))
        }
    }

    @Test func negativeShotsIsRejected() async {
        await #expect(processExitsWith: .failure) {
            _ = QuantumState(qubits: 1).sample(shots: -1)
        }
    }

    @Test func readoutErrorOutsideZeroToOneIsRejected() async {
        await #expect(processExitsWith: .failure) {
            _ = QuantumState(qubits: 1).sample(shots: 1, readoutError: 1.5)
        }
    }
}

// MARK: - Sampling

@Suite("Sampling")
struct SamplingTests {
    private let bell = Circuit(qubits: 2) {
        H(0)
        CNOT(0, 1)
    }.run()

    @Test func sameSeedGivesSameCounts() {
        var first = SeededGenerator(seed: 42)
        var second = SeededGenerator(seed: 42)
        #expect(bell.sample(shots: 500, using: &first) == bell.sample(shots: 500, using: &second))
    }

    @Test func idealBellSamplingOnlyProduces00And11() {
        var generator = SeededGenerator(seed: 7)
        let counts = bell.sample(shots: 1000, using: &generator)
        #expect(Set(counts.keys).isSubset(of: ["00", "11"]))
        #expect(counts.values.reduce(0, +) == 1000)
        #expect((400...600).contains(counts["00", default: 0]))
    }

    @Test func certainStateAlwaysMeasuresTheSame() {
        var generator = SeededGenerator(seed: 1)
        let counts = Circuit(qubits: 2) { X(1) }.run().sample(shots: 100, using: &generator)
        #expect(counts == ["10": 100])
    }

    @Test func readoutErrorFlipsBitsAtTheGivenRate() {
        var generator = SeededGenerator(seed: 3)
        let counts = QuantumState(qubits: 1).sample(shots: 10_000, readoutError: 0.1, using: &generator)
        let flipped = Double(counts["1", default: 0]) / 10_000
        #expect(abs(flipped - 0.1) < 0.02)
    }

    @Test func zeroShotsGivesNoCounts() {
        #expect(QuantumState(qubits: 1).sample(shots: 0).isEmpty)
    }
}

// MARK: - OpenQASM

@Suite("OpenQASM")
struct QasmTests {
    @Test func bellCircuitExportsExpectedProgram() {
        let bell = Circuit(qubits: 2) {
            H(0)
            CNOT(0, 1)
        }
        #expect(bell.qasm == """
            OPENQASM 3.0;
            include "stdgates.inc";
            qubit[2] q;
            bit[2] c;
            h q[0];
            cx q[0], q[1];
            c = measure q;
            """)
    }

    @Test func gateNamesMatchStdgates() {
        let circuit = Circuit(qubits: 2) {
            X(0)
            Z(1)
            S(0)
            CZ(0, 1)
        }
        let body = circuit.qasm.split(separator: "\n").dropFirst(4).dropLast()
        #expect(body.map(String.init) == ["x q[0];", "z q[1];", "s q[0];", "cz q[0], q[1];"])
    }
}

// MARK: - Bits

@Suite("Bits")
struct BitsTests {
    @Test func bitsPutQubitZeroOnTheRight() {
        #expect(Bits.string(1, width: 3) == "001")
        #expect(Bits.string(6, width: 3) == "110")
    }
}
