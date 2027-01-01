extension W3C.WebAssembly.Instruction {

    @frozen public struct Address: Hashable {
        public var memory: Int
        public var offset: UInt32
        public var alignment: UInt32

        public init(memory: Ordinal = Ordinal(UInt(0)), offset: UInt32, alignment: UInt32) {
            self.memory = Int(bitPattern: memory)
            self.offset = offset
            self.alignment = alignment
        }
    }
}
