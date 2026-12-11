extension W3C.WebAssembly {
    @frozen public struct Global: Sendable, Hashable {
        public var kind: Kind
        public var initial: [Instruction]

        public init(kind: Kind, initial: [Instruction]) {
            self.kind = kind
            self.initial = initial
        }
    }
}
