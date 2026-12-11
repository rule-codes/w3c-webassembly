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
        let index = Int(bitPattern: position)
        let imported = imported
        let type: Int
        if imported.indices.contains(index) {
            type = imported[index].type
        } else if functions.indices.contains(index - imported.count) {
            type = functions[index - imported.count].type
        } else {
            return nil
        }
        return types.indices.contains(type) ? types[type] : nil
    }
}

extension W3C.WebAssembly.Module {
    @available(*, deprecated, message: "rewrite: signature(of: Ordinal(UInt($0)))")
    public func signature(of index: Int) -> W3C.WebAssembly.Signature? {
        signature(of: Ordinal(UInt(index)))
    }
}
