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
            #expect(try Self.body([0x3F, 0, 0x40, 0]) == [.memorySize(0), .memoryGrow(0)])
            #expect(try Self.body([0x43, 0, 0, 0x80, 0x3F]) == [.f32(0x3F80_0000)])
            #expect(try Self.body([0x44, 0, 0, 0, 0, 0, 0, 0xF0, 0x3F]) == [.f64(0x3FF0_0000_0000_0000)])
            #expect(try Self.body([0x1C, 1, 0x7F]) == [.selectOf([.i32])])
            #expect(try Self.body([0x0E, 2, 0, 1, 2]) == [.brTable([0, 1], otherwise: 2)])
            #expect(try Self.body([0x11, 0, 1]) == [.callIndirect(type: 0, table: 1)])
            #expect(try Self.body([0xFC, 7]) == [.saturating(.i64TruncSatF64U)])
            #expect(try Self.body([0xFC, 10, 0, 0, 0xFC, 11, 0]) == [.memoryCopy(to: 0, from: 0), .memoryFill(0)])
            #expect(try Self.body([0xFC, 12, 3, 1, 0xFC, 13, 3]) == [.tableInit(table: 1, element: 3), .elemDrop(3)])
            #expect(try Self.body([0xFC, 14, 1, 2]) == [.tableCopy(to: 1, from: 2)])
            #expect(try Self.body([0xFC, 15, 1, 0xFC, 16, 2, 0xFC, 17, 3]) == [.tableGrow(1), .tableSize(2), .tableFill(3)])
        }

        @Test
        func `An instruction that names a data segment is read where the data count is stated`() throws {
            let code = Self.section(10, [1, 9, 0, 0xFC, 8, 1, 0, 0xFC, 9, 1, 0x0B])
            let data = Self.section(11, [2, 1, 0, 1, 0])
            let module = try W3C.WebAssembly.Module.parse(
                Self.module(Self.types, Self.function, Self.section(12, [2]), code, data)
            )
            #expect(module.functions[0].body == [.memoryInit(memory: 0, data: 1), .dataDrop(1)])
        }

        @Test
        func `A table and a null reference have a reference type`() {
            #expect(Self.error([4, 4, 1, 0x7F, 0, 0]) == .byte(0x7F, offset: 11))
            #expect(Self.error([6, 6, 1, 0x70, 0, 0xD0, 0x7F, 0x0B]) == .byte(0x7F, offset: 14))
        }

        @Test
        func `An unknown prefixed opcode says where`() {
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

        static func error(_ sections: [UInt8]...) -> W3C.WebAssembly.Error? {
            do throws(W3C.WebAssembly.Error) {
                _ = try W3C.WebAssembly.Module.parse(module(sections.flatMap { $0 }))
                return nil
            } catch {
                return error
            }
        }

        static func error(body instructions: [UInt8]) -> W3C.WebAssembly.Error? {
            do throws(W3C.WebAssembly.Error) {
                _ = try body(instructions)
                return nil
            } catch {
                return error
            }
        }

        @Test
        func `A position past the functions, or a type past the types, has no signature`() {
            var module = W3C.WebAssembly.Module()
            module.types = [.init(parameters: [.i64], results: [])]
            module.imports = [.init(module: "e", name: "f", kind: .function(0)), .init(module: "e", name: "g", kind: .function(1))]
            module.functions = [.init(type: Ordinal(UInt(0)), locals: [], body: []), .init(type: Ordinal(UInt(1)), locals: [], body: [])]
            #expect(module.signature(of: Ordinal(UInt(0))) == module.types[0])
            #expect(module.signature(of: Ordinal(UInt(1))) == nil)
            #expect(module.signature(of: Ordinal(UInt(2))) == module.types[0])
            #expect(module.signature(of: Ordinal(UInt(3))) == nil)
            #expect(module.signature(of: Ordinal(UInt(4))) == nil)
            #expect(module.signature(of: Ordinal(UInt(Int.max))) == nil)
            #expect(module.signature(of: Ordinal(UInt(Int.max) + 1)) == nil)
            #expect(module.signature(of: Ordinal(UInt.max)) == nil)
            module.functions[0].type = -1
            #expect(module.signature(of: Ordinal(UInt(2))) == nil)
        }

        @Test
        func `A block states no type, a result or the index of a type`() throws {
            #expect(try Self.body([0x02, 0x40, 0x01, 0x0B]) == [.block(.empty, [.nop])])
            #expect(try Self.body([0x03, 0x7E, 0x00, 0x0B]) == [.loop(.result(.i64), [.unreachable])])
            #expect(try Self.body([0x02, 0x00, 0x0B]) == [.block(.type(0), [])])
            #expect(try Self.body([0x02, 0xFF, 0xFF, 0xFF, 0xFF, 0x0F, 0x0B]) == [.block(.type(4_294_967_295), [])])
            #expect(try Self.body([0x04, 0x40, 0x0F, 0x0B]) == [.if(.empty, then: [.return], else: [])])
            #expect(Self.error(body: [0x02, 0x80, 0x80, 0x80, 0x80, 0x10, 0x0B]) == .number(offset: 27))
            #expect(Self.error(body: [0x02, 0x41, 0x0B]) == .number(offset: 27))
        }

        @Test
        func `An instruction without operands, or with one index, is read as itself`() throws {
            #expect(try Self.body([0x0C, 1, 0x0D, 2, 0x10, 3]) == [.br(1), .brIf(2), .call(3)])
            #expect(try Self.body([0x1A, 0x1B, 0xD1]) == [.drop, .select, .refIsNull])
            #expect(try Self.body([0x21, 1, 0x22, 2, 0x23, 3, 0x24, 4]) == [.localSet(1), .localTee(2), .globalGet(3), .globalSet(4)])
            #expect(try Self.body([0x25, 5, 0x26, 6]) == [.tableGet(5), .tableSet(6)])
            #expect(try Self.body([0xD0, 0x70, 0xD2, 7]) == [.refNull(.funcref), .refFunc(7)])
            #expect(try Self.body([0x10, 0xFF, 0xFF, 0xFF, 0xFF, 0x0F]) == [.call(4_294_967_295)])
            #expect(Self.error(body: [0x14]) == .opcode(0x14, offset: 26))
            #expect(Self.error(body: [0x06]) == .opcode(0x06, offset: 26))
        }

        @Test
        func `A memory instruction names its memory, and a memory argument only where its flags say so`() throws {
            #expect(try Self.body([0x3F, 1, 0x40, 2]) == [.memorySize(1), .memoryGrow(2)])
            #expect(try Self.body([0xFC, 10, 1, 2, 0xFC, 11, 3]) == [.memoryCopy(to: 1, from: 2), .memoryFill(3)])
            let code = Self.section(10, [1, 6, 0, 0xFC, 8, 1, 2, 0x0B])
            let data = Self.section(11, [2, 1, 0, 1, 0])
            let module = try W3C.WebAssembly.Module.parse(Self.module(Self.types, Self.function, Self.section(12, [2]), code, data))
            #expect(module.functions[0].body == [.memoryInit(memory: 2, data: 1)])
            #expect(try Self.body([0x28, 0x42, 3, 8]) == [.load(.i32Load, .init(memory: Ordinal(UInt(3)), offset: 8, alignment: 2))])
            #expect(try Self.body([0x36, 0x40, 1, 4]) == [.store(.i32Store, .init(memory: Ordinal(UInt(1)), offset: 4, alignment: 0))])
            #expect(Self.error(body: [0x28, 0x80, 1, 0]) == .number(offset: 27))
        }

        @Test
        func `A tail call names what an ordinary call names`() throws {
            #expect(try Self.body([0x12, 3]) == [.returnCall(3)])
            #expect(try Self.body([0x13, 1, 2]) == [.returnCallIndirect(type: 1, table: 2)])
        }

        @Test
        func `Locals are the values of each group, as often as it counts`() throws {
            let code = Self.section(10, [1, 8, 3, 2, 0x7F, 0, 0x7E, 1, 0x7D, 0x0B])
            let module = try W3C.WebAssembly.Module.parse(Self.module(Self.types, Self.function, code))
            #expect(module.functions[0].locals == [.i32, .i32, .f32])
        }

        @Test
        func `A section, a body and an expression end where they say`() {
            #expect(Self.error([1, 2, 0, 0]) == .length(offset: 8))
            #expect(Self.error([10, 2, 0, 0]) == .length(offset: 8))
            #expect(Self.error(Self.types, Self.function, [10, 5, 1, 3, 0, 0x0B, 0x0B]) == .length(offset: 24))
            #expect(Self.error([6, 4, 1, 0x7F, 0, 0x05]) == .byte(0x05, offset: 13))
            #expect(Self.error(Self.function, [10, 1, 0]) == .functions(declared: 1, defined: 0))
        }

        @Test
        func `What ends too soon says where`() {
            #expect(Self.error([1]) == .end(offset: 9))
            #expect(Self.error([1, 0x80]) == .end(offset: 9))
            #expect(Self.error([1, 1]) == .end(offset: 10))
            #expect(Self.error([1, 0xFF, 0xFF, 0xFF, 0xFF, 0x0F]) == .end(offset: 14))
            #expect(Self.error([1, 0x80, 0x80, 0x80, 0x80, 0x10]) == .number(offset: 9))
            #expect(Self.error([1, 1, 1]) == .end(offset: 11))
            #expect(Self.error([6, 4, 1, 0x7F, 0, 0x41]) == .end(offset: 14))
            #expect(Self.error([6, 5, 1, 0x7F, 0, 0x42, 0x80]) == .end(offset: 14))
            #expect(Self.error([6, 9, 1, 0x7F, 0, 0x41, 0x80, 0x80, 0x80, 0x80, 0x10]) == .number(offset: 14))
            #expect(Self.error([6, 7, 1, 0x7D, 0, 0x43, 0, 0, 0]) == .end(offset: 14))
        }

        @Test
        func `A name is UTF-8, and a byte with a fixed meaning has one of its values`() {
            #expect(Self.error([0, 2, 1, 0xFF]) == .name(offset: 10))
            #expect(Self.error([1, 2, 1, 0x5F]) == .byte(0x5F, offset: 11))
            #expect(Self.error([1, 4, 1, 0x60, 1, 0x00]) == .byte(0, offset: 13))
            #expect(Self.error([2, 4, 1, 0, 0, 4]) == .byte(4, offset: 13))
            #expect(Self.error([5, 3, 1, 2, 0]) == .byte(2, offset: 11))
            #expect(Self.error([7, 3, 1, 0, 4]) == .byte(4, offset: 12))
            #expect(Self.error([9, 2, 1, 8]) == .byte(8, offset: 11))
            #expect(Self.error([9, 3, 1, 1, 1]) == .byte(1, offset: 12))
            #expect(Self.error([11, 2, 1, 3]) == .byte(3, offset: 11))
        }

        @Test
        func `An element segment of expressions without a kind holds functions`() throws {
            let segment = Self.section(9, [1, 4, 0x41, 0, 0x0B, 1, 0xD2, 2, 0x0B])
            let module = try W3C.WebAssembly.Module.parse(Self.module(segment))
            #expect(module.elements == [.init(mode: .active(table: 0, offset: [.i32(0)]), kind: .funcref, initial: [[.refFunc(2)]])])
        }
    }
}
