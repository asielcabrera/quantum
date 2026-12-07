#if canImport(TabularData)
import TabularData

@available(macOS 12, iOS 15, tvOS 15, watchOS 8, *)
enum DataFrames {
    /// Converts the table into a DataFrame with typed columns.
    /// Also useful to sort, filter or export to CSV with `writeCSV(to:)`.
    static func make(from table: Table) -> DataFrame {
        var frame = DataFrame()
        for (index, name) in table.columns.enumerated() {
            let cells = table.rows.map { $0[index] }
            if let ints = integers(cells) {
                frame.append(column: Column<Int>(name: name, contents: ints))
            } else if let doubles = decimals(cells) {
                frame.append(column: Column<Double>(name: name, contents: doubles))
            } else {
                frame.append(column: Column<String>(name: name, contents: cells.map(\.formatted)))
            }
        }
        return frame
    }

    static func integers(_ cells: [Cell]) -> [Int]? {
        var result: [Int] = []
        for cell in cells {
            guard case let .integer(n) = cell else { return nil }
            result.append(n)
        }
        return result
    }

    static func decimals(_ cells: [Cell]) -> [Double]? {
        var result: [Double] = []
        for cell in cells {
            guard case let .decimal(x) = cell else { return nil }
            result.append((x * 1000).rounded() / 1000)
        }
        return result
    }
}
#endif
