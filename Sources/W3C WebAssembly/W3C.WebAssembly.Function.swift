extension W3C.WebAssembly {
    /// A function of the module: the index of its type, its locals after its parameters, and its body.
    public struct Function: Sendable, Hashable {
        public var type: Int
        public var locals: [Value]
        public var body: [Instruction]

        /// A function whose type is at index `type` of the module's types.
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
