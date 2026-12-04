public import Byte

extension W3C.WebAssembly {
    /// Bytes for a memory: placed when the module starts, at an offset, or kept until an instruction copies them.
    public struct Data: Sendable, Hashable {
        public var memory: Int
        /// The constant expression of where the bytes go, or nil for passive data.
        public var offset: [Instruction]?
        public var bytes: [Byte]

        /// Bytes for the memory at index `memory`.
        public init(memory: Ordinal, offset: [Instruction]?, bytes: [Byte]) {
            self.memory = Int(bitPattern: memory)
            self.offset = offset
            self.bytes = bytes
        }
    }
}

extension W3C.WebAssembly.Data {
    @available(*, deprecated, message: "rewrite: Data.init(memory: Ordinal(UInt($0)), offset: $1, bytes: $2)")
    public init(memory: Int, offset: [W3C.WebAssembly.Instruction]?, bytes: [Byte]) {
        self.init(memory: Ordinal(UInt(memory)), offset: offset, bytes: bytes)
    }
}
