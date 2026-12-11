extension W3C.WebAssembly.Import {
    @frozen public enum Kind: Sendable, Hashable {
        case function(Int)
        case table(W3C.WebAssembly.Table)
        case memory(W3C.WebAssembly.Limits)
        case global(W3C.WebAssembly.Global.Kind)
    }
}
