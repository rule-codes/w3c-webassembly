extension W3C.WebAssembly.Instruction {

    @frozen public struct Address: Sendable, Hashable {
        public var offset: UInt32
        public var alignment: UInt32

        public init(offset: UInt32, alignment: UInt32) {
            self.offset = offset
            self.alignment = alignment
        }
    }
}
