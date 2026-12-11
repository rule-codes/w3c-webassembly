extension W3C.WebAssembly.Global {
    @frozen public struct Kind: Sendable, Hashable {
        public var value: W3C.WebAssembly.Value
        public var mutable: Bool

        public init(value: W3C.WebAssembly.Value, mutable: Bool) {
            self.value = value
            self.mutable = mutable
        }
    }
}
