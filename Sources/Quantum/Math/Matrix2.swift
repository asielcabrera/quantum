/// The 2×2 matrix of a single-qubit gate: [[a, b], [c, d]].
///
/// Applied to a qubit `α|0⟩ + β|1⟩`, it produces `(a·α + b·β)|0⟩ + (c·α + d·β)|1⟩`.
public struct Matrix2: Sendable, Equatable {
    public let a, b, c, d: Complex

    public init(a: Complex, b: Complex, c: Complex, d: Complex) {
        self.a = a
        self.b = b
        self.c = c
        self.d = d
    }
}
