extension W3C.WebAssembly {
    @frozen public struct Element: Sendable, Hashable {
        public var mode: Mode
        public var kind: Value
        public var initial: [[Instruction]]

        public init(mode: Mode, kind: Value, initial: [[Instruction]]) {
            self.mode = mode
            self.kind = kind
            self.initial = initial
        }
    }
}
