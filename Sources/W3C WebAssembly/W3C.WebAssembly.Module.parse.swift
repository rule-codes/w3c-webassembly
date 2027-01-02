internal import Binary
public import Byte
internal import Ordinal
internal import Span

extension W3C.WebAssembly.Module {
    public static func parse(_ bytes: [Byte]) throws(W3C.WebAssembly.Error) -> Self {
        let header: [UInt8] = [0x00, 0x61, 0x73, 0x6D, 0x01, 0x00, 0x00, 0x00]
        guard bytes.prefix(8).lazy.map({ $0.bitPattern }).elementsEqual(header) else { throw .header }
        var module = Self()
        var types: [Int] = []
        var bodies = 0
        var order = 0
        var segments: Int?
        var reader = W3C.WebAssembly.Reader(Binary.Reader(storage: bytes.span))
        _ = try reader.split(8)
        while !reader.isAtEnd {
            let start = reader.offset
            let id = try reader.byte()
            let length = try reader.unsigned()
            var section = try reader.split(length)
            if id != 0 {
                let place = try Self.place(of: id, at: start)
                guard place > order else { throw .order(id, offset: start) }
                order = place
            }
            switch id {
            case 3: types = try section.vector { reader throws(W3C.WebAssembly.Error) in try reader.index() }

            case 10:
                let found = try section.vector { reader throws(W3C.WebAssembly.Error) in try reader.body() }
                guard section.isAtEnd else { throw .length(offset: start) }
                bodies = found.count
                guard found.count == types.count else { throw .functions(declared: types.count, defined: found.count) }
                module.functions = zip(types, found).map { .init(type: Ordinal(UInt(bitPattern: $0)), locals: $1.locals, body: $1.body) }

            case 12: segments = try section.index()

            default: try module.read(id, from: &section, at: start)
            }
            guard section.isAtEnd else { throw .length(offset: start) }
        }
        guard bodies == types.count else { throw .functions(declared: types.count, defined: bodies) }
        let required = segments == nil && module.functions.contains { $0.body.contains(where: { $0.namesData }) }
        guard !required, segments ?? module.data.count == module.data.count else {
            throw .data(declared: segments, defined: module.data.count)
        }
        return module
    }

    private static func place(of id: UInt8, at start: Int) throws(W3C.WebAssembly.Error) -> Int {
        switch id {
        case 1...9: Int(id)
        case 12: 10
        case 10: 11
        case 11: 12
        default: throw .byte(id, offset: start)
        }
    }

    private mutating func read(_ id: UInt8, from section: inout W3C.WebAssembly.Reader, at start: Int) throws(W3C.WebAssembly.Error) {
        switch id {
        case 0:
            let name = try section.name()
            custom.append(.init(name: name, bytes: section.rest()))

        case 1: types = try section.vector { reader throws(W3C.WebAssembly.Error) in try reader.signature() }
        case 2: imports = try section.vector { reader throws(W3C.WebAssembly.Error) in try reader.imported() }
        case 4: tables = try section.vector { reader throws(W3C.WebAssembly.Error) in try reader.table() }
        case 5: memories = try section.vector { reader throws(W3C.WebAssembly.Error) in try reader.limits() }

        case 6:
            globals = try section.vector { reader throws(W3C.WebAssembly.Error) in
                .init(kind: try reader.global(), initial: try reader.expression())
            }

        case 7: exports = try section.vector { reader throws(W3C.WebAssembly.Error) in try reader.exported() }
        case 8: self.start = try section.index()
        case 9: elements = try section.vector { reader throws(W3C.WebAssembly.Error) in try reader.element() }
        case 11: data = try section.vector { reader throws(W3C.WebAssembly.Error) in try reader.data() }
        default: throw .byte(id, offset: start)
        }
    }
}

extension W3C.WebAssembly.Reader {
    fileprivate mutating func signature() throws(W3C.WebAssembly.Error) -> W3C.WebAssembly.Signature {
        let start = offset
        let form = try byte()
        guard form == 0x60 else { throw .byte(form, offset: start) }
        let parameters = try vector { reader throws(W3C.WebAssembly.Error) in try reader.value() }
        return .init(parameters: parameters, results: try vector { reader throws(W3C.WebAssembly.Error) in try reader.value() })
    }

    fileprivate mutating func imported() throws(W3C.WebAssembly.Error) -> W3C.WebAssembly.Import {
        let module = try name()
        let name = try name()
        let start = offset
        let byte = try byte()
        let kind: W3C.WebAssembly.Import.Kind
        switch byte {
        case 0: kind = .function(try index())
        case 1: kind = .table(try table())
        case 2: kind = .memory(try limits())
        case 3: kind = .global(try global())
        default: throw .byte(byte, offset: start)
        }
        return .init(module: module, name: name, kind: kind)
    }

    fileprivate mutating func exported() throws(W3C.WebAssembly.Error) -> W3C.WebAssembly.Export {
        let name = try name()
        let start = offset
        let byte = try byte()
        guard let kind = W3C.WebAssembly.Export.Kind(rawValue: byte) else { throw .byte(byte, offset: start) }
        return .init(name: name, kind: kind, index: Ordinal(UInt(bitPattern: try index())))
    }

    fileprivate mutating func body() throws(W3C.WebAssembly.Error) -> (locals: [W3C.WebAssembly.Value], body: [W3C.WebAssembly.Instruction]) {
        let start = offset
        let length = try unsigned()
        var inner = try split(length)
        let groups = try inner.vector { reader throws(W3C.WebAssembly.Error) -> (count: Int, value: W3C.WebAssembly.Value) in
            let count = try reader.index()
            return (count, try reader.value())
        }
        var total: UInt64 = 0
        for group in groups {
            total += UInt64(group.count)
            guard total <= UInt64(UInt32.max) else { throw .number(offset: start) }
        }
        var locals: [W3C.WebAssembly.Value] = []
        for (count, value) in groups { locals += Array(repeating: value, count: count) }
        let body = try inner.expression()
        guard inner.isAtEnd else { throw .length(offset: start) }
        return (locals, body)
    }

    fileprivate mutating func data() throws(W3C.WebAssembly.Error) -> W3C.WebAssembly.Data {
        let start = offset
        let mode = try unsigned()
        guard mode < 3 else { throw .byte(UInt8(truncatingIfNeeded: mode), offset: start) }
        let memory = mode == 2 ? try index() : 0
        let offset = mode == 1 ? nil : try expression()
        let length = try unsigned()
        return .init(memory: Ordinal(UInt(bitPattern: memory)), offset: offset, bytes: try bytes(length))
    }

    fileprivate mutating func element() throws(W3C.WebAssembly.Error) -> W3C.WebAssembly.Element {
        let start = offset
        let form = try unsigned()
        guard form < 8 else { throw .byte(UInt8(truncatingIfNeeded: form), offset: start) }
        let mode: W3C.WebAssembly.Element.Mode
        if form & 1 == 0 {
            let table = form & 2 == 0 ? 0 : try index()
            mode = .active(table: table, offset: try expression())
        } else {
            mode = form & 2 == 0 ? .passive : .declarative
        }
        let expressions = form & 4 != 0
        var kind = W3C.WebAssembly.Value.funcref
        if form & 3 != 0 {
            if expressions {
                kind = try reference()
            } else {
                let start = self.offset
                let byte = try byte()
                guard byte == 0 else { throw .byte(byte, offset: start) }
            }
        }
        let initial = try vector { reader throws(W3C.WebAssembly.Error) -> [W3C.WebAssembly.Instruction] in
            expressions ? try reader.expression() : [.refFunc(try reader.index())]
        }
        return .init(mode: mode, kind: kind, initial: initial)
    }
}
