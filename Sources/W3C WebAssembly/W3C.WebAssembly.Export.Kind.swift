extension W3C.WebAssembly.Export {
    @frozen public enum Kind: UInt8, Hashable, CaseIterable {
        case function = 0
        case table = 1
        case memory = 2
        case global = 3
    }
}
