/// **CZ** (controlled Z). Descriptive alias: `ControlledPhaseFlip`.
///
/// Flips the sign of \|11⟩ and leaves \|00⟩, \|01⟩ and \|10⟩ unchanged.
/// On its own it changes no probability, but combined with other gates it produces
/// interference; that is why it is the core of Grover's oracle.
/// It is symmetric: it does not matter which qubit is the control.
public struct CZ: CircuitComponent, Sendable {
    public let control: Int
    public let target: Int
    public init(_ control: Int, _ target: Int) {
        self.control = control
        self.target = target
    }
    public var gates: [Gate] {
        [.controlled(name: "cz", matrix: GateMatrices.z, control: control, target: target)]
    }
}
