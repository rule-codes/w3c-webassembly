extension W3C.WebAssembly {
    @frozen public struct Limits: Sendable, Hashable {
        public var minimum: UInt32
        public var maximum: UInt32?

        public init(minimum: UInt32, maximum: UInt32? = nil) {
            self.minimum = minimum
            self.maximum = maximum
        }
    }
}
