public enum Bits {
    /// Writes `value` in binary with `width` digits. Qubit 0 goes on the right, as in Qiskit.
    /// Example: `Bits.string(2, width: 2)` returns `"10"`.
    public static func string(_ value: Int, width: Int) -> String {
        String((0..<width).reversed().map { value & (1 << $0) != 0 ? "1" : "0" })
    }
}
