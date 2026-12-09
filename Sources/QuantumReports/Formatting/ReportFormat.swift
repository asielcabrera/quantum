/// Text formatting shared by every report.
public enum ReportFormat {
    /// Rounds to 3 decimals; values that round to zero are written as `"0"`.
    public static func number(_ x: Double) -> String {
        let rounded = (x * 1000).rounded() / 1000
        return rounded == 0 ? "0" : "\(rounded)"
    }

    /// Writes a complex number, hiding a zero real or imaginary part (e.g. `"0.5-0.5i"`, `"-1.0i"`).
    public static func complex(_ z: Complex) -> String {
        if abs(z.im) < 1e-12 { return number(z.re) }
        if abs(z.re) < 1e-12 { return "\(number(z.im))i" }
        return "\(number(z.re))\(z.im < 0 ? "" : "+")\(number(z.im))i"
    }

    /// Wraps bits in ket notation: `"01"` → `"|01⟩"`.
    public static func ket(_ bits: String) -> String {
        "|\(bits)⟩"
    }

    /// A horizontal bar whose length is `fraction` of `width` characters, rounded down.
    public static func bar(fraction: Double, width: Int) -> String {
        // The small epsilon keeps values like 0.7 × 10 = 6.999… from losing a block.
        let length = Int((fraction * Double(width) + 1e-9).rounded(.down))
        return String(repeating: "█", count: max(0, length))
    }
}
