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
