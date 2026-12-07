/// Anything that can be written inside a `Circuit { … }` or `Block { … }`.
/// To create your own gate, conform to this protocol and return its `gates`.
public protocol CircuitComponent {
    var gates: [Gate] { get }
}
