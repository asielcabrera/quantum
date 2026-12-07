// Descriptive names for the standard gates.
// They are the exact same types: `BitFlip(0)` and `X(0)` are interchangeable.
// The short names (X, H, CNOT…) are the vocabulary of textbooks, Qiskit and OpenQASM.

/// Flips the qubit (\|0⟩ ↔ \|1⟩). See `X`.
public typealias BitFlip = X

/// Flips the sign of \|1⟩. See `Z`.
public typealias PhaseFlip = Z

/// Multiplies \|1⟩ by *i*. See `S`.
public typealias QuarterPhase = S

/// Puts the qubit into a 50/50 superposition. See `H`.
public typealias Superpose = H

/// Flips the target only when the control is 1; creates entanglement. See `CNOT`.
public typealias ControlledFlip = CNOT

/// Flips the sign of \|11⟩. See `CZ`.
public typealias ControlledPhaseFlip = CZ
