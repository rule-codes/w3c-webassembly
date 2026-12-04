extension W3C.WebAssembly.Instruction {
    /// What a block takes and gives: nothing, one result, or a function type by its index.
    public enum Block: Sendable, Hashable {
        case empty
        case result(W3C.WebAssembly.Value)
        case type(Int)
    }
}
