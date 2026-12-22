import Testing
import W3C_WebAssembly

enum `W3C.WebAssembly Tests` {}

extension `W3C.WebAssembly Tests` {
    @Suite
    struct Module {
        static func module(_ sections: [UInt8]...) -> [Byte] {
            ([0x00, 0x61, 0x73, 0x6D, 0x01, 0x00, 0x00, 0x00] + sections.flatMap { $0 }).map(Byte.init(bitPattern:))
        }

        static let types: [UInt8] = [1, 7, 1, 0x60, 2, 0x7F, 0x7F, 1, 0x7F]
        static let function: [UInt8] = [3, 2, 1, 0]

        @Test
        func `A function that adds its parameters is read with its type, export and body`() throws {
            let export: [UInt8] = [7, 7, 1, 3, 0x61, 0x64, 0x64, 0, 0]
            let code: [UInt8] = [10, 9, 1, 7, 0, 0x20, 0, 0x20, 1, 0x6A, 0x0B]
            let module = try W3C.WebAssembly.Module.parse(Self.module(Self.types, Self.function, export, code))
            #expect(module.signature(of: Ordinal(UInt(0))) == .init(parameters: [.i32, .i32], results: [.i32]))
            #expect(module.exports == [.init(name: "add", kind: .function, index: Ordinal(UInt(0)))])
            #expect(module.functions[0].body == [.localGet(0), .localGet(1), .numeric(.i32Add)])
        }

        @Test
        func `Blocks nest, and an else is its own run`() throws {
            let code: [UInt8] = [10, 15, 1, 13, 0, 0x20, 0, 0x04, 0x7F, 0x41, 0x7F, 0x05, 0x20, 1, 0x0B, 0x0B]
            var bytes = code
            bytes[1] = UInt8(code.count - 2)
            bytes[3] = UInt8(code.count - 4)
            let module = try W3C.WebAssembly.Module.parse(Self.module(Self.types, Self.function, bytes))
            #expect(module.functions[0].body == [.localGet(0), .if(.result(.i32), then: [.i32(-1)], else: [.localGet(1)])])
        }

        static func section(_ id: UInt8, _ contents: [UInt8]) -> [UInt8] { [id, UInt8(contents.count)] + contents }

        static func body(_ instructions: [UInt8]) throws(W3C.WebAssembly.Error) -> [W3C.WebAssembly.Instruction] {
            let run = [0] + instructions + [0x0B]
            let code = section(10, [1, UInt8(run.count)] + run)
            return try W3C.WebAssembly.Module.parse(module(types, function, code)).functions[0].body
        }

        @Test
        func `Every section is read into its values`() throws {
            let imports: [UInt8] =
                [4]
                + [1, 0x65, 1, 0x66, 0, 1]
                + [1, 0x65, 1, 0x74, 1, 0x70, 0, 1]
                + [1, 0x65, 1, 0x6D, 2, 1, 1, 2]
                + [1, 0x65, 1, 0x67, 3, 0x7F, 0]
            let elements: [UInt8] =
                [4]
                + [0, 0x41, 0, 0x0B, 1, 1]
                + [1, 0, 1, 1]
                + [6, 1, 0x41, 0, 0x0B, 0x6F, 1, 0xD0, 0x6F, 0x0B]
                + [7, 0x70, 1, 0xD2, 1, 0x0B]
            let module = try W3C.WebAssembly.Module.parse(
                Self.module(
                    Self.section(0, [4, 0x6E, 0x61, 0x6D, 0x65, 1, 2]),
                    Self.section(1, [2, 0x60, 0, 0, 0x60, 1, 0x7F, 0]),
                    Self.section(2, imports),
                    Self.section(3, [1, 0]),
                    Self.section(4, [1, 0x6F, 1, 2, 3]),
                    Self.section(5, [1, 0, 1]),
                    Self.section(6, [1, 0x7E, 1, 0x42, 5, 0x0B]),
                    Self.section(8, [1]),
                    Self.section(9, elements),
                    Self.section(12, [3]),
                    Self.section(10, [1, 2, 0, 0x0B]),
                    Self.section(11, [3, 0, 0x41, 0, 0x0B, 1, 9, 1, 1, 8, 2, 1, 0x41, 0, 0x0B, 1, 7])
                )
            )
            #expect(module.custom == [.init(name: "name", bytes: [1, 2].map(Byte.init(bitPattern:)))])
            #expect(
                module.imports == [
                    .init(module: "e", name: "f", kind: .function(1)),
                    .init(module: "e", name: "t", kind: .table(.init(element: .funcref, limits: .init(minimum: 1)))),
                    .init(module: "e", name: "m", kind: .memory(.init(minimum: 1, maximum: 2))),
                    .init(module: "e", name: "g", kind: .global(.init(value: .i32, mutable: false))),
                ]
            )
            #expect(module.tables == [.init(element: .externref, limits: .init(minimum: 2, maximum: 3))])
            #expect(module.memories == [.init(minimum: 1)])
            #expect(module.globals == [.init(kind: .init(value: .i64, mutable: true), initial: [.i64(5)])])
            #expect(module.start == 1)
            #expect(
                module.elements == [
                    .init(mode: .active(table: 0, offset: [.i32(0)]), kind: .funcref, initial: [[.refFunc(1)]]),
                    .init(mode: .passive, kind: .funcref, initial: [[.refFunc(1)]]),
                    .init(mode: .active(table: 1, offset: [.i32(0)]), kind: .externref, initial: [[.refNull(.externref)]]),
                    .init(mode: .declarative, kind: .funcref, initial: [[.refFunc(1)]]),
                ]
            )
            #expect(
                module.data == [
                    .init(memory: Ordinal(UInt(0)), offset: [.i32(0)], bytes: [Byte(bitPattern: 9)]),
                    .init(memory: Ordinal(UInt(0)), offset: nil, bytes: [Byte(bitPattern: 8)]),
                    .init(memory: Ordinal(UInt(1)), offset: [.i32(0)], bytes: [Byte(bitPattern: 7)]),
                ]
            )
            #expect(module.imported.map(\.name) == ["f"])
            #expect(module.signature(of: Ordinal(UInt(0))) == .init(parameters: [.i32], results: []))
            #expect(module.signature(of: Ordinal(UInt(1))) == .init(parameters: [], results: []))
            #expect(module.signature(of: Ordinal(UInt(2))) == nil)
        }

        @Test
        func `An instruction is read with its operands in the order the format writes them`() throws {
            #expect(try Self.body([0x28, 2, 8]) == [.load(.i32Load, .init(offset: 8, alignment: 2))])
            #expect(try Self.body([0x36, 2, 4]) == [.store(.i32Store, .init(offset: 4, alignment: 2))])
            #expect(try Self.body([0x3F, 0, 0x40, 0]) == [.memorySize, .memoryGrow])
            #expect(try Self.body([0x43, 0, 0, 0x80, 0x3F]) == [.f32(0x3F80_0000)])
            #expect(try Self.body([0x44, 0, 0, 0, 0, 0, 0, 0xF0, 0x3F]) == [.f64(0x3FF0_0000_0000_0000)])
            #expect(try Self.body([0x1C, 1, 0x7F]) == [.selectOf([.i32])])
            #expect(try Self.body([0x0E, 2, 0, 1, 2]) == [.brTable([0, 1], otherwise: 2)])
            #expect(try Self.body([0x11, 0, 1]) == [.callIndirect(type: 0, table: 1)])
            #expect(try Self.body([0xFC, 7]) == [.saturating(.i64TruncSatF64U)])
            #expect(try Self.body([0xFC, 8, 1, 0, 0xFC, 9, 1]) == [.memoryInit(data: 1), .dataDrop(1)])
            #expect(try Self.body([0xFC, 10, 0, 0, 0xFC, 11, 0]) == [.memoryCopy, .memoryFill])
            #expect(try Self.body([0xFC, 12, 3, 1, 0xFC, 13, 3]) == [.tableInit(table: 1, element: 3), .elemDrop(3)])
            #expect(try Self.body([0xFC, 14, 1, 2]) == [.tableCopy(to: 1, from: 2)])
            #expect(try Self.body([0xFC, 15, 1, 0xFC, 16, 2, 0xFC, 17, 3]) == [.tableGrow(1), .tableSize(2), .tableFill(3)])
        }

        @Test
        func `A reserved byte that is not zero and an unknown prefixed opcode say where`() {
            #expect(throws: W3C.WebAssembly.Error.byte(1, offset: 27)) { try Self.body([0x3F, 1]) }
            #expect(throws: W3C.WebAssembly.Error.opcode(0xFC12, offset: 26)) { try Self.body([0xFC, 18]) }
        }

        @Test
        func `What is not a module says why and where`() {
            #expect(throws: W3C.WebAssembly.Error.header) { try W3C.WebAssembly.Module.parse([]) }
            #expect(throws: W3C.WebAssembly.Error.byte(13, offset: 8)) { try W3C.WebAssembly.Module.parse(Self.module([13, 0])) }
            #expect(throws: W3C.WebAssembly.Error.functions(declared: 1, defined: 0)) {
                try W3C.WebAssembly.Module.parse(Self.module(Self.types, Self.function))
            }
            #expect(throws: W3C.WebAssembly.Error.opcode(0xFD, offset: 26)) {
                try W3C.WebAssembly.Module.parse(Self.module(Self.types, Self.function, [10, 5, 1, 3, 0, 0xFD, 0x0B]))
            }
        }
    }
}
