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

extension W3C.WebAssembly.Function {
    @available(*, deprecated, message: "rewrite: Function.init(type: Ordinal(UInt($0)), locals: $1, body: $2)")
    public init(type: Int, locals: [W3C.WebAssembly.Value], body: [W3C.WebAssembly.Instruction]) {
        self.init(type: Ordinal(UInt(type)), locals: locals, body: body)
    }
}
