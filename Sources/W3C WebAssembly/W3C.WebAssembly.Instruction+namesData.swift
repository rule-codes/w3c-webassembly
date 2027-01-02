extension W3C.WebAssembly.Instruction {
    var namesData: Bool {
        switch self {
        case .memoryInit, .dataDrop: true
        case .block(_, let body), .loop(_, let body): body.contains(where: { $0.namesData })
        case .if(_, let then, let otherwise): then.contains(where: { $0.namesData }) || otherwise.contains(where: { $0.namesData })
        default: false
        }
    }
}
