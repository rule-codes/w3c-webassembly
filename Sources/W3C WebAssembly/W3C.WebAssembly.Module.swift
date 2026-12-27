extension W3C.WebAssembly {
    @frozen public struct Module: Sendable, Hashable {
        public var types: [Signature] = []
        public var imports: [Import] = []
        public var functions: [Function] = []
        public var tables: [Table] = []
        public var memories: [Limits] = []
        public var globals: [Global] = []
        public var exports: [Export] = []
        public var start: Int?
        public var elements: [Element] = []
        public var data: [Data] = []
        public var custom: [Section] = []

        public init() {}
    }
}

extension W3C.WebAssembly.Module {
    public var imported: [(module: String, name: String, type: Int)] {
        imports.compactMap {
            guard case .function(let type) = $0.kind else { return nil }
            return ($0.module, $0.name, type)
        }
    }

    public func signature(of position: Ordinal) -> W3C.WebAssembly.Signature? {
        guard let index = Int(exactly: position) else { return nil }
        let imported = imported
        let type: Int
        if index < imported.count {
            type = imported[index].type
        } else {
            let place = index - imported.count
            guard place < functions.count else { return nil }
            type = functions[place].type
        }
        guard type >= 0, type < types.count else { return nil }
        return types[type]
    }
}
