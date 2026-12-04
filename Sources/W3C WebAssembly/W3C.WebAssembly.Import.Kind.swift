extension W3C.WebAssembly.Import {
    /// What is imported, with its type.
    public enum Kind: Sendable, Hashable {
        /// A function, by the index of its type.
        case function(Int)
        case table(W3C.WebAssembly.Table)
        case memory(W3C.WebAssembly.Limits)
        case global(W3C.WebAssembly.Global.Kind)
    }
}
