enum Sampling {
    /// Picks a random index according to the probabilities (the "collapse").
    static func pick<G: RandomNumberGenerator>(_ probs: [Double], using generator: inout G) -> Int {
        var r = Double.random(in: 0..<1, using: &generator)
        for (i, p) in probs.enumerated() {
            r -= p
            if r < 0 { return i }
        }
        return probs.count - 1
    }
}
