// Plain `import` (no `@testable`): the tests in this target only use the library's public API.
import Testing
import Quantum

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

let tolerance = 1e-9

func expectProbabilities(_ state: QuantumState, _ expected: [Double]) {
    #expect(state.probabilities.count == expected.count)
    for (actual, wanted) in zip(state.probabilities, expected) {
        #expect(abs(actual - wanted) < tolerance, "got \(state.probabilities), expected \(expected)")
    }
}

/// The Bell circuit, used by several suites.
let bellCircuit = Circuit(qubits: 2) {
    H(0)
    CNOT(0, 1)
}
