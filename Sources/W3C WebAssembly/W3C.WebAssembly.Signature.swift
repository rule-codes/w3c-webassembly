extension W3C.WebAssembly {
    @frozen public struct Signature: Sendable, Hashable {
        public var parameters: [Value]
        public var results: [Value]

        public init(parameters: [Value], results: [Value]) {
            self.parameters = parameters
            self.results = results
        }
    }
}
