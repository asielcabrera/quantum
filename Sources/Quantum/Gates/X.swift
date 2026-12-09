/// **X** (quantum NOT). Descriptive alias: `BitFlip`.
///
/// Flips the qubit: \|0⟩ → \|1⟩ and \|1⟩ → \|0⟩. It is the equivalent of the classical NOT.
public struct X: CircuitComponent, Sendable {
    public let qubit: Int
    public init(_ qubit: Int) { self.qubit = qubit }
    public var gates: [Gate] { [.single(name: "x", matrix: GateMatrices.x, target: qubit)] }
}
