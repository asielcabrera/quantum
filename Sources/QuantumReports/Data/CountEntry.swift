/// One measurement outcome with how often it appeared, ready to present.
public struct CountEntry: Equatable, Sendable {
    /// The measured bits, qubit 0 on the right (e.g. `"01"`).
    public let outcome: String
    /// How many shots gave this outcome.
    public let count: Int
    /// `count` divided by the total number of shots.
    public let frequency: Double

    public init(outcome: String, count: Int, frequency: Double) {
        self.outcome = outcome
        self.count = count
        self.frequency = frequency
    }

    /// Converts the counts returned by `QuantumState.sample(shots:)` into entries sorted by outcome.
    /// The total number of shots comes from the counts themselves, so it can never disagree.
    public static func entries(from counts: [String: Int]) -> [CountEntry] {
        let total = counts.values.reduce(0, +)
        return counts.sorted { $0.key < $1.key }.map { outcome, count in
            CountEntry(outcome: outcome, count: count, frequency: Double(count) / Double(total))
        }
    }
}
