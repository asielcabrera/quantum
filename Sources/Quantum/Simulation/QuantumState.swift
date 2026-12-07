/// The state of `qubitCount` qubits, stored as one complex amplitude per basis state.
public struct QuantumState: Sendable {
    public let qubitCount: Int
    /// 2ⁿ amplitudes, one per bit combination. Index `i` is the state |`Bits.string(i)`⟩.
    public private(set) var amplitudes: [Complex]

    /// Starts in |00…0⟩.
    public init(qubits: Int) {
        precondition(qubits > 0, "a state needs at least 1 qubit")
        qubitCount = qubits
        amplitudes = Array(repeating: .zero, count: 1 << qubits)
        amplitudes[0] = .one
    }

    /// The probability of measuring each basis state (|amplitude|²).
    public var probabilities: [Double] { amplitudes.map(\.probability) }

    /// Applies one gate to the state. Stops the program if the gate is invalid for this state.
    public mutating func apply(_ gate: Gate) {
        gate.validate(qubitCount: qubitCount)
        switch gate {
        case let .single(_, matrix, target):
            apply(matrix, target: target, control: nil)
        case let .controlled(_, matrix, control, target):
            apply(matrix, target: target, control: control)
        }
    }

    /// Applies the 2×2 matrix to every pair of amplitudes that differ only
    /// in bit `target`. With a `control`, only where that bit is 1.
    private mutating func apply(_ m: Matrix2, target: Int, control: Int?) {
        let targetBit = 1 << target
        for i in 0..<amplitudes.count where i & targetBit == 0 {
            if let control, i & (1 << control) == 0 { continue }
            let j = i | targetBit
            let a0 = amplitudes[i]
            let a1 = amplitudes[j]
            amplitudes[i] = m.a * a0 + m.b * a1
            amplitudes[j] = m.c * a0 + m.d * a1
        }
    }

    /// Measures every qubit `shots` times and counts each outcome.
    /// - Parameters:
    ///   - readoutError: probability of misreading each bit (simulates hardware noise).
    ///   - generator: source of randomness; pass a seeded one for reproducible results.
    public func sample<G: RandomNumberGenerator>(
        shots: Int,
        readoutError: Double = 0,
        using generator: inout G
    ) -> [String: Int] {
        precondition(shots >= 0, "shots cannot be negative (\(shots))")
        precondition((0...1).contains(readoutError), "readoutError must be between 0 and 1 (\(readoutError))")
        let probs = probabilities
        var counts: [String: Int] = [:]
        for _ in 0..<shots {
            var outcome = Sampling.pick(probs, using: &generator)
            if readoutError > 0 {
                for q in 0..<qubitCount where Double.random(in: 0..<1, using: &generator) < readoutError {
                    outcome ^= 1 << q
                }
            }
            counts[Bits.string(outcome, width: qubitCount), default: 0] += 1
        }
        return counts
    }

    /// Same as `sample(shots:readoutError:using:)`, using the system generator.
    public func sample(shots: Int, readoutError: Double = 0) -> [String: Int] {
        var generator = SystemRandomNumberGenerator()
        return sample(shots: shots, readoutError: readoutError, using: &generator)
    }
}
