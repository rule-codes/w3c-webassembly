extension W3C.WebAssembly.Instruction {
    @frozen public enum Block: Hashable {
        case empty
        case result(W3C.WebAssembly.Value)
        case type(Int)
    }
}
