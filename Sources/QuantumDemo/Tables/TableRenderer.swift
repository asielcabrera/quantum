enum TableRenderer {
    /// Picks the backend at compile time and at run time.
    static func render(_ table: Table) -> String {
        #if canImport(TabularData)
        if #available(macOS 12, iOS 15, tvOS 15, watchOS 8, *) {
            return TabularBackend.render(table)
        }
        #endif
        return PlainBackend.render(table)
    }

    static var backendName: String {
        #if canImport(TabularData)
        if #available(macOS 12, iOS 15, tvOS 15, watchOS 8, *) {
            return "TabularData (DataFrame)"
        }
        #endif
        return "plain text"
    }
}
