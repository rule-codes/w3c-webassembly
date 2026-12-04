extension W3C.WebAssembly {
    /// References for a table.
    public struct Element: Sendable, Hashable {
        public var mode: Mode
        public var kind: Value
        /// One constant expression for each reference.
        public var initial: [[Instruction]]

        public init(mode: Mode, kind: Value, initial: [[Instruction]]) {
            self.mode = mode
            self.kind = kind
            self.initial = initial
        }
    }
}
