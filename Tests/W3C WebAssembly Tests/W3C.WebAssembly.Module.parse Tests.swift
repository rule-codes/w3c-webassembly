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

    enum Expectation: String {
        case accepted
        case refused
    }

    enum Unrun: String {
        case text = "the module is in text form, and the package reads the binary form alone"
        case execution = "it needs a running module, and the package does not execute"
        case validation = "the module is decoded, but that it is invalid is not judged: the package does not validate"
    }

    struct Case {
        let name: String
        let bytes: [UInt8]
        let expectation: Expectation
    }

    struct Suite {
        var cases: [Case] = []
        var unrun: [String: Int] = [:]

        mutating func count(_ reason: Unrun, in file: String) {
            unrun["\(file)\t\(reason.rawValue)", default: 0] += 1
        }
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
                    if head == "assert_invalid" { suite.count(.validation, in: file) }
                    let expectation: Expectation = head == "assert_malformed" ? .refused : .accepted
                    suite.cases.append(.init(name: "\(file):\(line)", bytes: bytes, expectation: expectation))
                } else {
                    suite.count(module.isModule ? .text : .execution, in: file)
                }
            }
        }
        return suite
    }

    static func outcome(of bytes: [UInt8]) -> (expectation: Expectation, detail: String) {
        do throws(W3C.WebAssembly.Error) {
            _ = try W3C.WebAssembly.Module.parse(bytes.map(Byte.init(bitPattern:)))
            return (.accepted, "accepted")
        } catch {
            return (.refused, "\(error)")
        }
    }

    static func rows(_ name: String) throws -> [[String]] {
        try String(contentsOf: fixtures.appendingPathComponent(name), encoding: .utf8)
            .split(separator: "\n")
            .map { $0.split(separator: "\t").map(String.init) }
    }

    @Test(.hang)
    func `Every binary case of the testsuite is run, and each that differs is listed with its reason`() throws {
        let suite = try Self.suite()
        let listed = try Self.rows("Differences.tsv")
        let differing = suite.cases.filter { Self.outcome(of: $0.bytes).expectation != $0.expectation }
        #expect(differing.map(\.name) == listed.map { $0[0] })
        #expect(listed.allSatisfy { $0.count == 2 })
        #expect(suite.cases.count == 1126)
    }

    @Test(.hang)
    func `Every case that is not run is counted under its file and reason`() throws {
        let unrun = try Self.suite().unrun.map { "\($0.key)\t\($0.value)" }.sorted()
        #expect(unrun == (try Self.rows("Unrun.tsv").map { $0.joined(separator: "\t") }))
    }
}
