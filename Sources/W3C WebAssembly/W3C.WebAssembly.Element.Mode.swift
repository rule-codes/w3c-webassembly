extension W3C.WebAssembly.Element {
    @frozen public enum Mode: Sendable, Hashable {
        case active(table: Int, offset: [W3C.WebAssembly.Instruction])
        case passive
        case declarative
    }
}
