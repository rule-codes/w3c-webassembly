extension W3C.WebAssembly.Instruction {

    /// Where a load or a store reaches: an offset added to its operand, and the alignment promised, as a power of two.
    public struct Address: Sendable, Hashable {
        public var offset: UInt32
        public var alignment: UInt32

        public init(offset: UInt32, alignment: UInt32) {
            self.offset = offset
            self.alignment = alignment
        }
    }
}
