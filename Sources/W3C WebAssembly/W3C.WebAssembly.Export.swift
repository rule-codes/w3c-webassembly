extension W3C.WebAssembly {
    @frozen public struct Export: Sendable, Hashable {
        public var name: String
        public var kind: Kind
        public var index: Int

        public init(name: String, kind: Kind, index: Ordinal) {
            self.name = name
            self.kind = kind
            self.index = Int(bitPattern: index)
        }
    }
}
