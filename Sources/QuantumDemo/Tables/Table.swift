/// Backend-neutral table model: it knows nothing about TabularData.
struct Table: Sendable {
    let columns: [String]
    let rows: [[Cell]]
}
