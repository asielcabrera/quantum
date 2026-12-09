/// **Hadamard**. Descriptive alias: `Superpose`.
///
/// Puts the qubit into a 50/50 superposition:
/// - \|0⟩ → 0.707·\|0⟩ + 0.707·\|1⟩
/// - \|1⟩ → 0.707·\|0⟩ − 0.707·\|1⟩
///
/// Applying it twice undoes the effect (interference): `H` + `H` returns to the original state.
public struct H: CircuitComponent, Sendable {
    public let qubit: Int
    public init(_ qubit: Int) { self.qubit = qubit }
    public var gates: [Gate] { [.single(name: "h", matrix: GateMatrices.h, target: qubit)] }
}
