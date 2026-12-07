/// Turns a `Table` into text.
public enum TableRenderer {
    public enum Style: Sendable {
        /// TabularData (DataFrame) where available, plain text otherwise.
        case automatic
        /// Box-drawing characters; the same output on every platform.
        case plain
    }

    /// Picks the backend at compile time and at run time.
    public static func render(_ table: Table, style: Style = .automatic) -> String {
        if style == .automatic {
            #if canImport(TabularData)
            if #available(macOS 12, iOS 15, tvOS 15, watchOS 8, *) {
                return TabularBackend.render(table)
            }
            #endif
        }
        return PlainBackend.render(table)
    }

    /// The backend that `.automatic` uses on this platform.
    public static var backendName: String {
        #if canImport(TabularData)
        if #available(macOS 12, iOS 15, tvOS 15, watchOS 8, *) {
            return "TabularData (DataFrame)"
        }
        #endif
        return "plain text"
    }
}
