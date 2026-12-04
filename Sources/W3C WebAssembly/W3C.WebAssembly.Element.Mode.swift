extension W3C.WebAssembly.Element {
    /// When the references go into a table.
    public enum Mode: Sendable, Hashable {
        case active(table: Int, offset: [W3C.WebAssembly.Instruction])
        case passive
        case declarative
    }
}
