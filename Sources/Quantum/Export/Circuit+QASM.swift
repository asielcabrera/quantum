extension Circuit {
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
