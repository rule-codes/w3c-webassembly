extension W3C.WebAssembly {
    @frozen public struct Table: Hashable {
        public var element: Value
        public var limits: Limits

        public init(element: Value, limits: Limits) {
            self.element = element
            self.limits = limits
        }
    }
}
