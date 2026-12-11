extension W3C.WebAssembly.Instruction {
    @frozen public enum Load: UInt8, Sendable, Hashable, CaseIterable {
        case i32Load = 0x28
        case i64Load = 0x29
        case f32Load = 0x2A
        case f64Load = 0x2B
        case i32Load8S = 0x2C
        case i32Load8U = 0x2D
        case i32Load16S = 0x2E
        case i32Load16U = 0x2F
        case i64Load8S = 0x30
        case i64Load8U = 0x31
        case i64Load16S = 0x32
        case i64Load16U = 0x33
        case i64Load32S = 0x34
        case i64Load32U = 0x35
    }
}
