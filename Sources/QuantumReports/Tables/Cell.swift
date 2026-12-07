/// A typed cell, so TabularData can create Int/Double/String columns.
public enum Cell: Sendable, Equatable {
    case text(String)
    case integer(Int)
    case decimal(Double)

    /// The cell as text; decimals are rounded with `ReportFormat.number`.
    public var formatted: String {
        switch self {
        case let .text(s): return s
        case let .integer(n): return String(n)
        case let .decimal(x): return ReportFormat.number(x)
        }
    }

    /// Numeric cells are right-aligned by the plain-text renderer.
    public var isNumeric: Bool {
        if case .text = self { return false }
        return true
    }
}
