# Quantum

A minimal state-vector quantum simulator for Swift, with a SwiftUI-style DSL and OpenQASM 3 export. No dependencies beyond the standard library.

```swift
import Quantum

let bell = Circuit(qubits: 2) {
    H(0)          // superposition
    CNOT(0, 1)    // entanglement
}

bell.run().probabilities          // ≈ [0.5, 0.0, 0.0, 0.5] → only |00⟩ or |11⟩
bell.run().sample(shots: 1000)    // ["00": 507, "11": 493]
print(bell.qasm)                  // OpenQASM 3 program
```

## Quick path

1. Add the package and depend on the `Quantum` product (or `QuantumReports` if you also want reports).
2. `import Quantum` and build a `Circuit { … }`.
3. Call `run()` for exact amplitudes, `sample(shots:)` for measurements, or `qasm` to export.
4. To present results, `import QuantumReports` and use `BasicReport` or [write your own](#writing-your-own-report).

To see every example in action:

```bash
swift run QuantumDemo
swift test
```

## Man pages

Reference pages live in `man/`, in mdoc format:

| Section | Pages |
|---------|-------|
| 1 | `QuantumDemo` |
| 3 | `Quantum`, `Circuit`, `QuantumState`, `Gate`, `Grover2`, `QuantumReports`, `Report`, `BasicReport`, `MarkdownReport` |

Each gate, alias and circuit type also has its own name, so `man 3 CNOT` opens `Gate` and `man 3 Block` opens `Circuit`.

```bash
man -M "$PWD/man" 1 QuantumDemo       # read without installing
man -M "$PWD/man" 3 Circuit

export MANPATH="$PWD/man:$(manpath)"   # or add them to your manual path
man 3 QuantumState
```

> Pass an absolute path to `-M`: macOS `man` changes into the manual directory before reading the page, so a relative path such as `./man` is not found.

## Package layout

| Target | Kind | What it holds |
|--------|------|---------------|
| `Quantum` | Library | The simulator: state, gates, DSL, sampling, OpenQASM export, Grover blocks |
| `QuantumReports` | Library | The `Report` protocol, `BasicReport`, `MarkdownReport`, and the tools to build your own. Re-exports `Quantum` |
| `QuantumDemo` | Executable | Examples printed with `BasicReport`, and the Bell state again with `MarkdownReport` |
| `QuantumTests` | Tests | Simulator tests, using only the public API (`import Quantum`) |
| `QuantumReportsTests` | Tests | Report tests, using only the public API (`import QuantumReports`) |

Inside `Sources/Quantum`, folders follow the domain:

| Folder | Contents |
|--------|----------|
| `Math/` | `Complex`, `Matrix2` |
| `Gates/` | `Gate`, `GateMatrices`, `H`, `X`, `Z`, `S`, `CNOT`, `CZ` and their aliases |
| `Circuits/` | `Circuit`, `Block`, the `CircuitBuilder` DSL and `CircuitComponent` |
| `Simulation/` | `QuantumState`, sampling, `Bits` |
| `Export/` | OpenQASM 3 export |
| `Algorithms/` | `Grover2` |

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

## Reports

`QuantumReports` presents results. `import QuantumReports` is enough: it re-exports `Quantum`.

```swift
import QuantumReports

let report = BasicReport()
report.section("Bell state")
report.amplitudes(bell.run())                  // table: State | Amplitude | Probability
report.counts(bell.run().sample(shots: 1000))  // table: Outcome | Count | Frequency | Histogram
```

| `BasicReport` option | Default | Effect |
|----------------------|---------|--------|
| `output` | `.standardOutput` | Where the text goes (see `ReportOutput`) |
| `histogramWidth` | `30` | Maximum length of a histogram bar |
| `tableStyle` | `.automatic` | `.automatic` uses TabularData where available; `.plain` gives the same box tables everywhere |

`MarkdownReport` writes the same results as GitHub-flavored Markdown (a `##` heading per section and a table per result), ready to paste into a README, an issue or a notebook:

```swift
let markdown = MarkdownReport()          // or MarkdownReport(output: buffer.output)
markdown.section("Bell state")
markdown.counts(bell.run().sample(shots: 1000))
```

```markdown
## Bell state

| Outcome | Count | Frequency |
|:--|--:|--:|
| 00 | 492 | 0.492 |
| 11 | 508 | 0.508 |
```

Every report takes the same arguments, so switching formats is a one-line change.

### Writing your own report

Conform to `Report` (three methods: `section`, `amplitudes`, `counts`) and build it with these tools:

| Need | Tool |
|------|------|
| Amplitudes, already filtered and labeled | `state.amplitudeEntries()` → `[AmplitudeEntry]` (`index`, `bits`, `amplitude`, `probability`) |
| Counts, sorted with frequencies | `CountEntry.entries(from: counts)` → `[CountEntry]` (`outcome`, `count`, `frequency`) |
| Formatting | `ReportFormat.number`, `.complex`, `.ket`, `.bar(fraction:width:)` |
| Tables | `Table`, `Cell`, `TableRenderer.render(_:style:)` |
| Destination | `ReportOutput`: `.standardOutput`, `ReportBuffer().output`, or `ReportOutput { line in … }` |

```swift
struct BulletListReport: Report {
    var output: ReportOutput = .standardOutput

    func section(_ title: String) {
        output.write("# \(title)")
    }

    func amplitudes(_ state: QuantumState) {
        for entry in state.amplitudeEntries() {
            output.write("- \(ReportFormat.ket(entry.bits)): \(ReportFormat.number(entry.probability))")
        }
    }

    func counts(_ counts: [String: Int]) {
        for entry in CountEntry.entries(from: counts) {
            output.write("- \(entry.outcome): \(entry.count)")
        }
    }
}
```

Code written against `some Report` works with any of them, and `ReportBuffer` captures the text so you can test your report. For a complete reference, read `Sources/QuantumReports/MarkdownReport.swift`: it uses only these public tools.

## Validation

Invalid input stops the program with a message instead of producing a wrong result:

- a qubit index outside `0..<qubits`;
- a controlled gate whose control and target are the same qubit;
- a circuit or state with fewer than 1 qubit;
- negative `shots`, or `readoutError` outside `0…1`.

Circuits are validated when they are built, so errors show up before simulating or exporting.

## Exporting to real hardware

`circuit.qasm` returns an OpenQASM 3 program that uses the gate names from `stdgates.inc`. You can run it on IBM Quantum, Qiskit, Amazon Braket and other OpenQASM 3 tools.
