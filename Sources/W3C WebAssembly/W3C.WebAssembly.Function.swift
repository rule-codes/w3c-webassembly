extension W3C.WebAssembly {
    @frozen public struct Function: Sendable, Hashable {
        public var type: Int
        public var locals: [Value]
        public var body: [Instruction]

        public init(type: Ordinal, locals: [Value], body: [Instruction]) {
            self.type = Int(bitPattern: type)
            self.locals = locals
            self.body = body
        }
    }
}
