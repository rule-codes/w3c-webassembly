import Foundation
import Standard_Library_Extensions_Test_Support
import Testing
import W3C_WebAssembly

@Suite
struct `W3C.WebAssembly.Module.parse Tests` {
    enum Node {
        case atom(String)
        case string([UInt8])
        case list([Node], line: Int)
    }

    struct Script {
        let text: [UInt8]
        var index = 0
        var line = 1

        mutating func nodes() -> [Node] {
            var stack: [(nodes: [Node], line: Int)] = [([], 1)]
            while index < text.count {
                let byte = text[index]
                if byte == UInt8(ascii: "\n") {
                    line += 1
                    index += 1
                } else if byte == 0x20 || byte == 0x09 || byte == 0x0D {
                    index += 1
                } else if starts(";;") {
                    while index < text.count, text[index] != 0x0A { index += 1 }
                } else if starts("(;") {
                    comment()
                } else if byte == UInt8(ascii: "(") {
                    stack.append(([], line))
                    index += 1
                } else if byte == UInt8(ascii: ")") {
                    let list = stack.removeLast()
                    stack[stack.index(before: stack.endIndex)].nodes.append(.list(list.nodes, line: list.line))
                    index += 1
                } else if byte == UInt8(ascii: "\"") {
                    stack[stack.index(before: stack.endIndex)].nodes.append(.string(string()))
                } else {
                    stack[stack.index(before: stack.endIndex)].nodes.append(.atom(atom()))
                }
            }
            precondition(stack.count == 1, "A list is not closed")
            return stack[0].nodes
        }

        func starts(_ prefix: String) -> Bool {
            text[index...].starts(with: prefix.utf8)
        }

        mutating func comment() {
            var depth = 0
            repeat {
                if starts("(;") {
                    depth += 1
                    index += 2
                } else if starts(";)") {
                    depth -= 1
                    index += 2
                } else {
                    if text[index] == 0x0A { line += 1 }
                    index += 1
                }
            } while depth > 0
        }

        mutating func atom() -> String {
            let start = index
            let ends: Set<UInt8> = Set(" \t\r\n()\";".utf8)
            repeat { index += 1 } while index < text.count && !ends.contains(text[index])
            return String(decoding: text[start..<index], as: UTF8.self)
        }

        mutating func string() -> [UInt8] {
            var bytes: [UInt8] = []
            index += 1
            while text[index] != UInt8(ascii: "\"") {
                if text[index] != UInt8(ascii: "\\") {
                    bytes.append(text[index])
                    index += 1
                    continue
                }
                index += 1
                switch text[index] {
                case UInt8(ascii: "n"): bytes.append(0x0A)
                case UInt8(ascii: "t"): bytes.append(0x09)
                case UInt8(ascii: "r"): bytes.append(0x0D)
                case UInt8(ascii: "\""), UInt8(ascii: "'"), UInt8(ascii: "\\"): bytes.append(text[index])

                case UInt8(ascii: "u"):
                    let close = text[index...].firstIndex(of: UInt8(ascii: "}"))!
                    let digits = String(decoding: text[(index + 2)..<close], as: UTF8.self)
                    bytes += String(Unicode.Scalar(UInt32(digits, radix: 16)!)!).utf8
                    index = close

                default:
                    bytes.append(UInt8(String(decoding: text[index...(index + 1)], as: UTF8.self), radix: 16)!)
                    index += 1
                }
                index += 1
            }
            index += 1
            return bytes
        }
    }

    enum Expectation {
        case accepted
        case refused
    }

    enum Unrun {
        case text
        case execution
        case validation
    }

    enum Unread {
        case references
        case memory64
        case vectors
        case legacyExceptions
        case compactImports
        case exactImports
        case wideArithmetic

        init?(_ error: W3C.WebAssembly.Error) {
            switch error {
            case .byte(0x40, _), .byte(0x4E, _), .byte(0x5F, _), .byte(0x63, _), .byte(0x64, _): self = .references
            case .byte(0x04, _): self = .memory64
            case .opcode(0xFD, _): self = .vectors
            case .opcode(0x06, _): self = .legacyExceptions
            case .byte(0x7E, _), .byte(0x7F, _): self = .compactImports
            case .byte(0x20, _): self = .exactImports
            case .opcode(0xFC13...0xFC16, _): self = .wideArithmetic
            default: return nil
            }
        }
    }

    struct Case {
        let name: String
        let bytes: [UInt8]
        let expectation: Expectation
    }

    struct Suite {
        var cases: [Case] = []
        var unrun: [Unrun: Int] = [:]
    }

    static let fixtures = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Fixtures")

    static func binary(_ node: Node) -> (bytes: [UInt8]?, isModule: Bool) {
        guard case .list(let items, _) = node, case .atom("module") = items.first else { return (nil, false) }
        var rest = items.dropFirst()
        while case .atom(let word) = rest.first, word == "definition" || word.hasPrefix("$") { rest = rest.dropFirst() }
        if case .atom("instance") = rest.first { return (nil, false) }
        guard case .atom("binary") = rest.first else { return (nil, true) }
        let bytes = rest.dropFirst().flatMap { node -> [UInt8] in
            guard case .string(let bytes) = node else { return [] }
            return bytes
        }
        return (bytes, true)
    }

    static func suite() throws -> Suite {
        var suite = Suite()
        let directory = fixtures.appendingPathComponent("testsuite")
        let files = try FileManager.default.subpathsOfDirectory(atPath: directory.path)
            .filter { $0.hasSuffix(".wast") }
            .sorted()
        for file in files {
            var script = Script(text: Array(try Data(contentsOf: directory.appendingPathComponent(file))))
            for command in script.nodes() {
                guard case .list(let items, let line) = command, case .atom(let head) = items.first else {
                    preconditionFailure("A script holds commands")
                }
                let asserted = head.hasPrefix("assert_") && items.count > 1
                let module = binary(asserted ? items[1] : command)
                if let bytes = module.bytes {
                    if head == "assert_invalid" { suite.unrun[.validation, default: 0] += 1 }
                    let expectation: Expectation = head == "assert_malformed" ? .refused : .accepted
                    suite.cases.append(.init(name: "\(file):\(line)", bytes: bytes, expectation: expectation))
                } else {
                    suite.unrun[module.isModule ? .text : .execution, default: 0] += 1
                }
            }
        }
        return suite
    }

    static func error(of bytes: [UInt8]) -> W3C.WebAssembly.Error? {
        do throws(W3C.WebAssembly.Error) {
            _ = try W3C.WebAssembly.Module.parse(bytes.map(Byte.init(bitPattern:)))
            return nil
        } catch {
            return error
        }
    }

    @Test(.hang)
    func `Every binary case of the testsuite is read or refused as it says, but for the features the parser does not read`() throws {
        var unread: [Unread: Int] = [:]
        var unexplained: [String] = []
        for item in try Self.suite().cases {
            let error = Self.error(of: item.bytes)
            guard (error == nil) != (item.expectation == .accepted) else { continue }
            if let error, let feature = Unread(error) {
                unread[feature, default: 0] += 1
            } else {
                unexplained.append("\(item.name): \(error.map { "\($0)" } ?? "accepted")")
            }
        }
        #expect(unexplained == [])
        #expect(
            unread == [
                .references: 18, .memory64: 1, .vectors: 6, .legacyExceptions: 1, .compactImports: 6, .exactImports: 1,
                .wideArithmetic: 1,
            ]
        )
    }

    @Test(.hang)
    func `Every command of the testsuite is run, or counted under the reason it is not`() throws {
        let suite = try Self.suite()
        #expect(suite.cases.count == 1126)
        #expect(suite.unrun == [.text: 1022, .execution: 670, .validation: 15])
    }
}
