/// Building blocks of Grover's algorithm for 2 qubits (4 items).
/// A single iteration (oracle + diffusion) finds the marked state with probability 1.
public enum Grover2 {
    /// Oracle: marks (flips the sign of) the state `target` (0…3).
    public static func oracle(marking target: Int) -> Block {
        Block {
            for q in 0..<2 {
                if target & (1 << q) == 0 { X(q) }
            }
            CZ(0, 1)
            for q in 0..<2 {
                if target & (1 << q) == 0 { X(q) }
            }
        }
    }

    /// Diffusion: reflects every amplitude about their mean.
    public static func diffusion() -> Block {
        Block {
            H(0)
            H(1)
            X(0)
            X(1)
            CZ(0, 1)
            X(0)
            X(1)
            H(0)
            H(1)
        }
    }
}
