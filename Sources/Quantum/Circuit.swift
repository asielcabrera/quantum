/// A quantum circuit: a number of qubits and the list of gates applied to them, in order.
///
/// ```swift
/// let bell = Circuit(qubits: 2) {
///     H(0)
///     CNOT(0, 1)
/// }
/// let state = bell.run()
/// ```
public struct Circuit: Sendable {
    public let qubits: Int
    public let gates: [Gate]

    /// Validates the gates when the circuit is built, so it fails before simulating or exporting.
    public init(qubits: Int, @CircuitBuilder _ body: () -> [Gate]) {
        precondition(qubits > 0, "a circuit needs at least 1 qubit")
        let gates = body()
        for gate in gates { gate.validate(qubitCount: qubits) }
        self.qubits = qubits
        self.gates = gates
    }

    /// Simulates the circuit starting from |00…0⟩ and returns the final state.
    public func run() -> QuantumState {
        var state = QuantumState(qubits: qubits)
        for gate in gates { state.apply(gate) }
        return state
    }

    /// Exports to OpenQASM 3, the format understood by IBM, Qiskit, Braket, etc.
    public var qasm: String {
        var lines = [
            "OPENQASM 3.0;",
            "include \"stdgates.inc\";",
            "qubit[\(qubits)] q;",
            "bit[\(qubits)] c;",
        ]
        for gate in gates {
            switch gate {
            case let .single(name, _, target):
                lines.append("\(name) q[\(target)];")
            case let .controlled(name, _, control, target):
                lines.append("\(name) q[\(control)], q[\(target)];")
            }
        }
        lines.append("c = measure q;")
        return lines.joined(separator: "\n")
    }
}
