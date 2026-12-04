extension W3C.WebAssembly {
    /// A global of the module and the constant expression it starts from.
    public struct Global: Sendable, Hashable {
        public var kind: Kind
        public var initial: [Instruction]

        public init(kind: Kind, initial: [Instruction]) {
            self.kind = kind
            self.initial = initial
        }
    }
}
