# Quantum

A minimal state-vector quantum simulator for Swift, with a SwiftUI-style DSL and OpenQASM 3 export. No dependencies beyond the standard library.

```swift
import Quantum

let bell = Circuit(qubits: 2) {
    H(0)          // superposition
    CNOT(0, 1)    // entanglement
}

bell.run().probabilities          // [0.5, 0.0, 0.0, 0.5] → only |00⟩ or |11⟩
bell.run().sample(shots: 1000)    // ["00": 507, "11": 493]
print(bell.qasm)                  // OpenQASM 3 program
```

## Quick path

1. Add the package and depend on the `Quantum` product.
2. `import Quantum` and build a `Circuit { … }`.
3. Call `run()` for exact amplitudes, `sample(shots:)` for measurements, or `qasm` to export.

To see every example in action:

```bash
swift run QuantumDemo
swift test
```

## Package layout

| Target | Kind | What it holds |
|--------|------|---------------|
| `Quantum` | Library | State, gates, DSL, sampling, OpenQASM export, Grover blocks |
| `QuantumDemo` | Executable | Examples printed as tables (TabularData on Apple platforms, plain text elsewhere) |
| `QuantumTests` | Tests | Library tests, using only the public API (`import Quantum`) |
| `QuantumDemoTests` | Tests | Table and formatting tests |

## Concepts in 30 seconds

| Notation | Meaning |
|----------|---------|
| `\|0⟩`, `\|1⟩` | "ket" notation: a qubit that is 0 or 1 |
| `a·\|0⟩ + b·\|1⟩` | Superposition. `a` and `b` are **amplitudes** (complex numbers) |
| `\|a\|²` | Probability of measuring that state (Born rule) |
| `\|10⟩` | Several qubits: qubit 1 = 1, qubit 0 = 0. **Qubit 0 is on the right**, as in Qiskit |

A state of `n` qubits holds 2ⁿ amplitudes: `QuantumState.amplitudes[i]` is the amplitude of `|Bits.string(i, width: n)⟩`.

## Gates

Every gate has its standard name and a descriptive alias. Both are the same type, so you can mix them.

| Standard | Alias | Effect | OpenQASM |
|----------|-------|--------|----------|
| `H(q)` | `Superpose(q)` | 50/50 superposition; applied twice, it undoes itself | `h` |
| `X(q)` | `BitFlip(q)` | Flips `\|0⟩ ↔ \|1⟩` (quantum NOT) | `x` |
| `Z(q)` | `PhaseFlip(q)` | Flips the sign of `\|1⟩` | `z` |
| `S(q)` | `QuarterPhase(q)` | Multiplies `\|1⟩` by *i* | `s` |
| `CNOT(c, t)` | `ControlledFlip(c, t)` | Flips `t` only when `c` is 1; creates entanglement | `cx` |
| `CZ(c, t)` | `ControlledPhaseFlip(c, t)` | Flips the sign of `\|11⟩`; symmetric | `cz` |

> Prefer the standard names once you know them: they are the vocabulary of textbooks, Qiskit and OpenQASM.

## Building circuits

The DSL accepts `for`, `if` and `if/else`, and `Block` groups gates into reusable subcircuits:

```swift
let ghz = Circuit(qubits: 3) {
    H(0)
    for q in 1..<3 { CNOT(0, q) }
}

let grover = Circuit(qubits: 2) {
    H(0)
    H(1)
    Grover2.oracle(marking: 2)   // look for |10⟩
    Grover2.diffusion()
}
```

To create your own gate, conform to `CircuitComponent` and return its `gates`.

## Measuring

| Call | Result |
|------|--------|
| `state.sample(shots: 1000)` | Counts per outcome, e.g. `["00": 507, "11": 493]` |
| `state.sample(shots: 1000, readoutError: 0.03)` | Same, with a 3% chance of misreading each bit (hardware noise) |
| `state.sample(shots: 1000, using: &generator)` | Reproducible results with a seeded `RandomNumberGenerator` |

## Validation

Invalid input stops the program with a message instead of producing a wrong result:

- a qubit index outside `0..<qubits`;
- a controlled gate whose control and target are the same qubit;
- a circuit or state with fewer than 1 qubit;
- negative `shots`, or `readoutError` outside `0…1`.

Circuits are validated when they are built, so errors show up before simulating or exporting.

## Exporting to real hardware

`circuit.qasm` returns an OpenQASM 3 program that uses the gate names from `stdgates.inc`. You can run it on IBM Quantum, Qiskit, Amazon Braket and other OpenQASM 3 tools.
