/// **Z** (phase flip). Descriptive alias: `PhaseFlip`.
///
/// Leaves \|0⟩ unchanged and flips the sign of \|1⟩. It changes no probability;
/// it changes the phase, which only shows up once other gates produce interference.
public struct Z: CircuitComponent, Sendable {
    public let qubit: Int
    public init(_ qubit: Int) { self.qubit = qubit }
    public var gates: [Gate] { [.single(name: "z", matrix: GateMatrices.z, target: qubit)] }
}
