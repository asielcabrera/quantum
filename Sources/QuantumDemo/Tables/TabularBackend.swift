#if canImport(TabularData)
import TabularData

@available(macOS 12, iOS 15, tvOS 15, watchOS 8, *)
enum TabularBackend {
    static func render(_ table: Table) -> String {
        DataFrames.make(from: table).description(options: options)
    }

    static var options: FormattingOptions {
        FormattingOptions(
            maximumLineWidth: 120,
            maximumCellWidth: 45,
            maximumRowCount: 64,
            includesColumnTypes: false
        )
    }
}
#endif
