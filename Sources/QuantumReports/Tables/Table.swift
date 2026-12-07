/// Backend-neutral table model: it knows nothing about TabularData.
/// Every row must have one cell per column.
public struct Table: Sendable, Equatable {
    public let columns: [String]
    public let rows: [[Cell]]

    public init(columns: [String], rows: [[Cell]]) {
        precondition(rows.allSatisfy { $0.count == columns.count }, "every row needs \(columns.count) cells")
        self.columns = columns
        self.rows = rows
    }
}
