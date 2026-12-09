import Testing
import Quantum

@Suite("OpenQASM")
struct QASMTests {
    @Test func bellCircuitExportsExpectedProgram() {
        #expect(bellCircuit.qasm == """
            OPENQASM 3.0;
            include "stdgates.inc";
            qubit[2] q;
            bit[2] c;
            h q[0];
            cx q[0], q[1];
            c = measure q;
            """)
    }

    @Test func gateNamesMatchStdgates() {
        let circuit = Circuit(qubits: 2) {
            X(0)
            Z(1)
            S(0)
            CZ(0, 1)
        }
        let body = circuit.qasm.split(separator: "\n").dropFirst(4).dropLast()
        #expect(body.map(String.init) == ["x q[0];", "z q[1];", "s q[0];", "cz q[0], q[1];"])
    }
}
