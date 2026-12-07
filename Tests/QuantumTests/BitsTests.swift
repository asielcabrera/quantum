import Testing
import Quantum

@Suite("Bits")
struct BitsTests {
    @Test func bitsPutQubitZeroOnTheRight() {
        #expect(Bits.string(1, width: 3) == "001")
        #expect(Bits.string(6, width: 3) == "110")
    }
}
