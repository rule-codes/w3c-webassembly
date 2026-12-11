extension W3C.WebAssembly.Instruction {
    @frozen public enum Store: UInt8, Sendable, Hashable, CaseIterable {
        case i32Store = 0x36
        case i64Store = 0x37
        case f32Store = 0x38
        case f64Store = 0x39
        case i32Store8 = 0x3A
        case i32Store16 = 0x3B
        case i64Store8 = 0x3C
        case i64Store16 = 0x3D
        case i64Store32 = 0x3E
    }
}
