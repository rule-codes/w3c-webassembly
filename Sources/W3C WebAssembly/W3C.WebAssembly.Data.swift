public import Byte

extension W3C.WebAssembly {
    @frozen public struct Data: Sendable, Hashable {
        public var memory: Int
        public var offset: [Instruction]?
        public var bytes: [Byte]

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
