/// **S** (quarter-turn phase). Descriptive alias: `QuarterPhase`.
///
/// Leaves \|0⟩ unchanged and multiplies \|1⟩ by *i*. It changes no probability;
/// it changes the phase, which only shows up once other gates produce interference.
/// Two `S` gates in a row are equivalent to one `Z`.
public struct S: CircuitComponent, Sendable {
    public let qubit: Int
    public init(_ qubit: Int) { self.qubit = qubit }
    public var gates: [Gate] { [.single(name: "s", matrix: GateMatrices.s, target: qubit)] }
}
