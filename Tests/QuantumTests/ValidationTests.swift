import Testing
import Quantum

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
            state.apply(.single(name: "x", matrix: GateMatrices.x, target: 1))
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
