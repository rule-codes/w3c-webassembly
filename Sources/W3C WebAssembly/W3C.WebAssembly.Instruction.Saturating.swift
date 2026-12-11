extension W3C.WebAssembly.Instruction {
    @frozen public enum Saturating: UInt8, Sendable, Hashable, CaseIterable {
        case i32TruncSatF32S = 0x00
        case i32TruncSatF32U = 0x01
        case i32TruncSatF64S = 0x02
        case i32TruncSatF64U = 0x03
        case i64TruncSatF32S = 0x04
        case i64TruncSatF32U = 0x05
        case i64TruncSatF64S = 0x06
        case i64TruncSatF64U = 0x07
    }
}
