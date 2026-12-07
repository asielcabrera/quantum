/// One basis state of a `QuantumState`, ready to present.
public struct AmplitudeEntry: Equatable, Sendable {
    /// Position in `QuantumState.amplitudes`.
    public let index: Int
    /// The basis state as bits, qubit 0 on the right (e.g. `"01"`).
    public let bits: String
    public let amplitude: Complex

    public init(index: Int, bits: String, amplitude: Complex) {
        self.index = index
        self.bits = bits
        self.amplitude = amplitude
    }

    /// The probability of measuring this state (|amplitude|²).
    public var probability: Double { amplitude.probability }
}

extension QuantumState {
    /// The basis states whose probability is above `threshold`, in index order.
    /// The default hides states that are zero up to rounding errors;
    /// pass a negative threshold to list every state.
    public func amplitudeEntries(threshold: Double = 1e-12) -> [AmplitudeEntry] {
        amplitudes.enumerated()
            .filter { $0.element.probability > threshold }
            .map { AmplitudeEntry(index: $0.offset, bits: Bits.string($0.offset, width: qubitCount), amplitude: $0.element) }
    }
}
