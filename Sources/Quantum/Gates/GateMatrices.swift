/// Matrices of the standard single-qubit gates.
public enum GateMatrices {
    /// 1/√2, the factor that splits probability into equal halves.
    public static let r = 1 / 2.0.squareRoot()

    /// Hadamard: creates superposition.
    public static let h = Matrix2(a: Complex(r), b: Complex(r), c: Complex(r), d: Complex(-r))
    /// Quantum NOT: swaps |0⟩ and |1⟩.
    public static let x = Matrix2(a: .zero, b: .one, c: .one, d: .zero)
    /// Flips the sign of |1⟩.
    public static let z = Matrix2(a: .one, b: .zero, c: .zero, d: Complex(-1))
    /// Multiplies |1⟩ by i (a quarter turn of phase).
    public static let s = Matrix2(a: .one, b: .zero, c: .zero, d: Complex(0, 1))
}
