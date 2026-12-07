/// Where a report writes its text, one line at a time.
///
/// Use `.standardOutput` for the console, `ReportBuffer().output` to capture the text,
/// or your own closure to send it anywhere else (a file, a logger, a UI).
public struct ReportOutput {
    private let sink: (String) -> Void

    public init(_ sink: @escaping (String) -> Void) {
        self.sink = sink
    }

    /// Writes one line of text.
    public func write(_ line: String) {
        sink(line)
    }

    /// Prints each line to the console.
    public static var standardOutput: ReportOutput {
        ReportOutput { print($0) }
    }
}

/// Collects everything written to its `output` in memory. Useful for tests,
/// or to build the full text before saving or showing it.
public final class ReportBuffer {
    /// Every line written so far, each one followed by a newline.
    public private(set) var text = ""

    public init() {}

    public var output: ReportOutput {
        ReportOutput { [self] line in text += line + "\n" }
    }
}
