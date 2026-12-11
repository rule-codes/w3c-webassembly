extension W3C.WebAssembly {
    @frozen public struct Import: Sendable, Hashable {
        public var module: String
        public var name: String
        public var kind: Kind

        public init(module: String, name: String, kind: Kind) {
            self.module = module
            self.name = name
            self.kind = kind
        }
    }
}
