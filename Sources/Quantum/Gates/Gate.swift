/// An operation on the state, already resolved to its matrix.
/// DSL components (`H`, `CNOT`, …) are translated into this form.
public enum Gate: Sendable, Equatable {
    /// Applies `matrix` to qubit `target`. `name` is the OpenQASM gate name.
    case single(name: String, matrix: Matrix2, target: Int)
    /// Applies `matrix` to qubit `target` only when qubit `control` is 1.
    case controlled(name: String, matrix: Matrix2, control: Int, target: Int)

    /// Stops the program if the gate uses qubits that do not exist
    /// or if the control is the same qubit as the target.
    func validate(qubitCount: Int) {
        let valid = 0..<qubitCount
        switch self {
        case let .single(name, _, target):
            precondition(valid.contains(target), "\(name): qubit \(target) is out of range 0..<\(qubitCount)")
        case let .controlled(name, _, control, target):
            precondition(valid.contains(target), "\(name): target \(target) is out of range 0..<\(qubitCount)")
            precondition(valid.contains(control), "\(name): control \(control) is out of range 0..<\(qubitCount)")
            precondition(control != target, "\(name): control and target cannot be the same qubit (\(target))")
        }
    }
}
