/// Lets you write circuits SwiftUI-style, with `for`, `if` and `if/else` inside.
@resultBuilder
public enum CircuitBuilder {
    public static func buildExpression<C: CircuitComponent>(_ component: C) -> [Gate] {
        component.gates
    }
    public static func buildBlock(_ parts: [Gate]...) -> [Gate] { parts.flatMap { $0 } }
    public static func buildArray(_ parts: [[Gate]]) -> [Gate] { parts.flatMap { $0 } }
    public static func buildOptional(_ part: [Gate]?) -> [Gate] { part ?? [] }
    public static func buildEither(first part: [Gate]) -> [Gate] { part }
    public static func buildEither(second part: [Gate]) -> [Gate] { part }
}
