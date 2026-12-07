import Testing
import Quantum

@Suite("Sampling")
struct SamplingTests {
    private let bell = bellCircuit.run()

    @Test func sameSeedGivesSameCounts() {
        var first = SeededGenerator(seed: 42)
        var second = SeededGenerator(seed: 42)
        #expect(bell.sample(shots: 500, using: &first) == bell.sample(shots: 500, using: &second))
    }

    @Test func idealBellSamplingOnlyProduces00And11() {
        var generator = SeededGenerator(seed: 7)
        let counts = bell.sample(shots: 1000, using: &generator)
        #expect(Set(counts.keys).isSubset(of: ["00", "11"]))
        #expect(counts.values.reduce(0, +) == 1000)
        #expect((400...600).contains(counts["00", default: 0]))
    }

    @Test func certainStateAlwaysMeasuresTheSame() {
        var generator = SeededGenerator(seed: 1)
        let counts = Circuit(qubits: 2) { X(1) }.run().sample(shots: 100, using: &generator)
        #expect(counts == ["10": 100])
    }

    @Test func readoutErrorFlipsBitsAtTheGivenRate() {
        var generator = SeededGenerator(seed: 3)
        let counts = QuantumState(qubits: 1).sample(shots: 10_000, readoutError: 0.1, using: &generator)
        let flipped = Double(counts["1", default: 0]) / 10_000
        #expect(abs(flipped - 0.1) < 0.02)
    }

    @Test func zeroShotsGivesNoCounts() {
        #expect(QuantumState(qubits: 1).sample(shots: 0).isEmpty)
    }
}
