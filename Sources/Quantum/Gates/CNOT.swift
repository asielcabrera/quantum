/// **CNOT** (controlled NOT). Descriptive alias: `ControlledFlip`.
///
/// Applies an `X` (flip) to qubit `target` only when qubit `control` is 1:
///
/// | Before (control, target) | After |
/// |---|---|
/// | \|00⟩ | \|00⟩ |
/// | \|01⟩ | \|01⟩ |
/// | \|10⟩ | \|11⟩ |
/// | \|11⟩ | \|10⟩ |
///
/// If the control is in superposition, the result is **entangled**:
/// `H(0)` + `CNOT(0, 1)` produces the Bell state, where only 00 or 11 is ever measured.
/// In OpenQASM it is called `cx`.
public struct CNOT: CircuitComponent, Sendable {
    public let control: Int
    public let target: Int
    public init(_ control: Int, _ target: Int) {
        self.control = control
        self.target = target
    }
    public var gates: [Gate] {
        [.controlled(name: "cx", matrix: GateMatrices.x, control: control, target: target)]
    }
}
