extension W3C.WebAssembly {
    @frozen public enum Error: Swift.Error, Sendable, Hashable {
        case header
        case end(offset: Int)
        case number(offset: Int)
        case name(offset: Int)
        case byte(UInt8, offset: Int)
        case opcode(UInt32, offset: Int)
        case length(offset: Int)
        case functions(declared: Int, defined: Int)
    }
}
