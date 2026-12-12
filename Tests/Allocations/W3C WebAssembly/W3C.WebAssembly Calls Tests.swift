#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import W3C_WebAssembly

    extension Allocations {
        @Test func `W3C.WebAssembly values and the parse of a module count their calls`() throws {
            let header: [UInt8] = [0x00, 0x61, 0x73, 0x6D, 0x01, 0x00, 0x00, 0x00]
            let sections: [UInt8] = [
                1, 7, 1, 0x60, 2, 0x7F, 0x7F, 1, 0x7F,
                3, 2, 1, 0,
                7, 7, 1, 3, 0x61, 0x64, 0x64, 0, 0,
                10, 9, 1, 7, 0, 0x20, 0, 0x20, 1, 0x6A, 0x0B,
            ]
            let bytes = (header + sections).map(Byte.init(bitPattern:))
            let module = try W3C.WebAssembly.Module.parse(bytes)
            let first = Ordinal(UInt(0))
            let kind = W3C.WebAssembly.Global.Kind(value: .i32, mutable: false)
            let body: [W3C.WebAssembly.Instruction] = [.localGet(0), .localGet(1), .numeric(.i32Add)]
            let locals: [W3C.WebAssembly.Value] = [.i32]
            Self.record("W3C.WebAssembly.Export.init(name:kind:index:)", expected: 0) {
                Benchmark.consume(W3C.WebAssembly.Export(name: "add", kind: .function, index: first))
            }
            Self.record("W3C.WebAssembly.Global.init(kind:initial:)", expected: 0) {
                Benchmark.consume(W3C.WebAssembly.Global(kind: kind, initial: body))
            }
            Self.record("W3C.WebAssembly.Import.init(module:name:kind:)", expected: 0) {
                Benchmark.consume(W3C.WebAssembly.Import(module: "env", name: "add", kind: .global(kind)))
            }
            Self.record("W3C.WebAssembly.Data.init(memory:offset:bytes:)", expected: 0) {
                Benchmark.consume(W3C.WebAssembly.Data(memory: first, offset: body, bytes: bytes))
            }
            Self.record("W3C.WebAssembly.Function.init(type:locals:body:)", expected: 0) {
                Benchmark.consume(W3C.WebAssembly.Function(type: first, locals: locals, body: body))
            }
            Self.record("W3C.WebAssembly.Module.signature(of:)", expected: 0) {
                Benchmark.consume(module.signature(of: first))
            }
            Self.record("W3C.WebAssembly.Module.parse(_:)", expected: 14) {
                do { Benchmark.consume(try W3C.WebAssembly.Module.parse(bytes)) } catch {}
            }
            Self.record("W3C.WebAssembly.Section.init(name:bytes:)", expected: 0) {
                Benchmark.consume(W3C.WebAssembly.Section(name: "name", bytes: bytes))
            }
        }
    }
#endif
