/// A typed cell, so TabularData can create Int/Double/String columns.
enum Cell: Sendable {
    case text(String)
    case integer(Int)
    case decimal(Double)

    var formatted: String {
        switch self {
        case let .text(s): return s
        case let .integer(n): return String(n)
        case let .decimal(x): return Report.number(x)
        }
    }

    var isNumeric: Bool {
        if case .text = self { return false }
        return true
    }
}
