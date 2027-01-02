internal import Binary
internal import Byte
internal import Cardinal
internal import Ordinal
internal import Span

extension W3C.WebAssembly {
    struct Reader: ~Copyable, ~Escapable {
        var input: Binary.Reader<Swift.Span<Byte>>

        @_lifetime(copy input)
        init(_ input: consuming Binary.Reader<Swift.Span<Byte>>) {
            self.input = input
        }
    }
}

extension W3C.WebAssembly.Reader {
    var offset: Int { Int(bitPattern: input.index) }

    var isAtEnd: Bool { input.isAtEnd }

    var first: UInt8? { input.first?.bitPattern }

    mutating func byte() throws(W3C.WebAssembly.Error) -> UInt8 {
        do throws(Binary.Reader<Swift.Span<Byte>>.Error) {
            return try input.byte().bitPattern
        } catch {
            throw .end(offset: offset)
        }
    }

    @_lifetime(copy self)
    mutating func split(_ count: UInt32) throws(W3C.WebAssembly.Error) -> Self {
        do throws(Binary.Reader<Swift.Span<Byte>>.Error) {
            return Self(try input.split(Cardinal(UInt(count))))
        } catch {
            throw .end(offset: offset)
        }
    }

    mutating func bytes(_ count: UInt32) throws(W3C.WebAssembly.Error) -> [Byte] {
        var piece = try split(count)
        return piece.rest()
    }

    mutating func rest() -> [Byte] {
        let rest = Self.copy(input.bytes)
        input.finish()
        return rest
    }

    private static func copy(_ bytes: borrowing Swift.Span<Byte>) -> [Byte] {
        var copy: [Byte] = []
        copy.reserveCapacity(bytes.count)
        for index in bytes.indices { copy.append(bytes[index]) }
        return copy
    }

    mutating func unsigned() throws(W3C.WebAssembly.Error) -> UInt32 {
        let start = offset
        do throws(Binary.LEB128.Error) {
            return try input.leb128(UInt32.self)
        } catch {
            throw error == .unterminated ? .end(offset: offset) : .number(offset: start)
        }
    }

    mutating func index() throws(W3C.WebAssembly.Error) -> Int {
        let start = offset
        return try Self.index(try unsigned(), at: start)
    }

    static func index(_ number: UInt32, at start: Int) throws(W3C.WebAssembly.Error) -> Int {
        guard let index = Int(exactly: number) else { throw .number(offset: start) }
        return index
    }

    mutating func signed<Number: SignedInteger & FixedWidthInteger>(_: Number.Type) throws(W3C.WebAssembly.Error) -> Number {
        let start = offset
        do throws(Binary.LEB128.Error) {
            return try input.leb128(Number.self)
        } catch {
            throw error == .unterminated ? .end(offset: offset) : .number(offset: start)
        }
    }

    mutating func fixed<Number: UnsignedInteger & FixedWidthInteger>(_: Number.Type) throws(W3C.WebAssembly.Error) -> Number {
        do throws(Binary.Reader<Swift.Span<Byte>>.Error) {
            return try input.integer(Number.self, endianness: .little)
        } catch {
            throw .end(offset: offset)
        }
    }

    mutating func name() throws(W3C.WebAssembly.Error) -> String {
        let start = offset
        let length = try unsigned()
        guard let name = String(validating: try bytes(length).map({ $0.bitPattern }), as: UTF8.self) else { throw .name(offset: start) }
        return name
    }

    mutating func vector<Element>(_ element: (inout Self) throws(W3C.WebAssembly.Error) -> Element) throws(W3C.WebAssembly.Error) -> [Element] {
        let count = try unsigned()
        var elements: [Element] = []
        for _ in 0..<count { elements.append(try element(&self)) }
        return elements
    }

    mutating func value() throws(W3C.WebAssembly.Error) -> W3C.WebAssembly.Value {
        let start = offset
        let byte = try byte()
        guard let value = W3C.WebAssembly.Value(rawValue: byte) else { throw .byte(byte, offset: start) }
        return value
    }

    mutating func reference() throws(W3C.WebAssembly.Error) -> W3C.WebAssembly.Value {
        let start = offset
        let byte = try byte()
        guard let value = W3C.WebAssembly.Value(rawValue: byte), value == .funcref || value == .externref else {
            throw .byte(byte, offset: start)
        }
        return value
    }

    mutating func flag() throws(W3C.WebAssembly.Error) -> Bool {
        let start = offset
        let byte = try byte()
        guard byte < 2 else { throw .byte(byte, offset: start) }
        return byte == 1
    }

    mutating func limits() throws(W3C.WebAssembly.Error) -> W3C.WebAssembly.Limits {
        let limited = try flag()
        return .init(minimum: try unsigned(), maximum: limited ? try unsigned() : nil)
    }

    mutating func table() throws(W3C.WebAssembly.Error) -> W3C.WebAssembly.Table {
        .init(element: try reference(), limits: try limits())
    }

    mutating func global() throws(W3C.WebAssembly.Error) -> W3C.WebAssembly.Global.Kind {
        .init(value: try value(), mutable: try flag())
    }
}
