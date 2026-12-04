extension W3C.WebAssembly {
    /// Something the module gives to outside, by name.
    public struct Export: Sendable, Hashable {
        public var name: String
        public var kind: Kind
        public var index: Int

        public init(name: String, kind: Kind, index: Int) {
            self.name = name
            self.kind = kind
            self.index = index
        }
    }
}
