extension W3C.WebAssembly {
    /// Something the module gives to outside, by name.
    public struct Export: Sendable, Hashable {
        public var name: String
        public var kind: Kind
        public var index: Int

        /// The export of the definition at position `index` of the index space `kind` names.
        public init(name: String, kind: Kind, index: Ordinal) {
            self.name = name
            self.kind = kind
            self.index = Int(bitPattern: index)
        }
    }
}

extension W3C.WebAssembly.Export {
    @available(*, deprecated, message: "rewrite: Export.init(name: $0, kind: $1, index: Ordinal(UInt($2)))")
    public init(name: String, kind: Kind, index: Int) {
        self.init(name: name, kind: kind, index: Ordinal(UInt(index)))
    }
}
