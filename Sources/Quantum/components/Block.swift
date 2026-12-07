/// Groups gates into a reusable block (a "subcircuit").
///
/// ```swift
/// let entangle = Block {
///     H(0)
///     CNOT(0, 1)
/// }
/// ```
public struct Block: CircuitComponent, Sendable {
    public let gates: [Gate]
    public init(@CircuitBuilder _ body: () -> [Gate]) { gates = body() }
}
