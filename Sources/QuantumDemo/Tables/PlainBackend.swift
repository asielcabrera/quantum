/// Built-in renderer using box-drawing characters. Works on every platform.
enum PlainBackend {
    static func render(_ table: Table) -> String {
        let text = table.rows.map { $0.map(\.formatted) }
        let widths = table.columns.indices.map { column in
            ([table.columns[column]] + text.map { $0[column] }).map(\.count).max() ?? 0
        }
        let numeric = table.columns.indices.map { column in
            !table.rows.isEmpty && table.rows.allSatisfy { $0[column].isNumeric }
        }

        var lines = [border("┌", "┬", "┐", widths)]
        lines.append(row(table.columns, widths, rightAligned: widths.map { _ in false }))
        lines.append(border("├", "┼", "┤", widths))
        for values in text {
            lines.append(row(values, widths, rightAligned: numeric))
        }
        lines.append(border("└", "┴", "┘", widths))
        return lines.joined(separator: "\n")
    }

    private static func border(_ left: String, _ middle: String, _ right: String, _ widths: [Int]) -> String {
        left + widths.map { String(repeating: "─", count: $0 + 2) }.joined(separator: middle) + right
    }

    private static func row(_ values: [String], _ widths: [Int], rightAligned: [Bool]) -> String {
        let cells = values.indices.map { i in
            " " + pad(values[i], to: widths[i], right: rightAligned[i]) + " "
        }
        return "│" + cells.joined(separator: "│") + "│"
    }

    private static func pad(_ value: String, to width: Int, right: Bool) -> String {
        let fill = String(repeating: " ", count: max(0, width - value.count))
        return right ? fill + value : value + fill
    }
}
