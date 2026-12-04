extension W3C.WebAssembly.Export {
    /// What is exported, by its byte in the binary format.
    public enum Kind: UInt8, Sendable, Hashable, CaseIterable {
        case function = 0
        case table = 1
        case memory = 2
        case global = 3
    }
}
