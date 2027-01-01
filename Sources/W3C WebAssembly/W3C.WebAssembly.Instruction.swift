extension W3C.WebAssembly {
    @frozen public indirect enum Instruction: Sendable, Hashable {
        case unreachable
        case nop
        case block(Block, [Instruction])
        case loop(Block, [Instruction])
        case `if`(Block, then: [Instruction], else: [Instruction])
        case br(Int)
        case brIf(Int)
        case brTable([Int], otherwise: Int)
        case `return`
        case call(Int)
        case callIndirect(type: Int, table: Int)
        case returnCall(Int)
        case returnCallIndirect(type: Int, table: Int)
        case drop
        case select
        case selectOf([Value])
        case localGet(Int)
        case localSet(Int)
        case localTee(Int)
        case globalGet(Int)
        case globalSet(Int)
        case tableGet(Int)
        case tableSet(Int)
        case load(Load, Address)
        case store(Store, Address)
        case memorySize(Int)
        case memoryGrow(Int)
        case memoryInit(memory: Int, data: Int)
        case dataDrop(Int)
        case memoryCopy(to: Int, from: Int)
        case memoryFill(Int)
        case tableInit(table: Int, element: Int)
        case elemDrop(Int)
        case tableCopy(to: Int, from: Int)
        case tableGrow(Int)
        case tableSize(Int)
        case tableFill(Int)
        case i32(Int32)
        case i64(Int64)
        case f32(UInt32)
        case f64(UInt64)
        case numeric(Numeric)
        case saturating(Saturating)
        case refNull(Value)
        case refIsNull
        case refFunc(Int)
    }
}
