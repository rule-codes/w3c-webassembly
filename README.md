# w3c-webassembly

An independent implementation of W3C WebAssembly. Not affiliated with, endorsed by or certified by the W3C.

Use this package when you have a WebAssembly binary and need its contents as values: types, imports, functions with their instructions, globals, exports and data.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/w3c-webassembly", branch: "main")`
- `.product(name: "W3C WebAssembly", package: "w3c-webassembly")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `W3C WebAssembly` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### W3C_WebAssembly

- `W3C.WebAssembly` (enum)
- `W3C.WebAssembly.Data` (struct)
- `W3C.WebAssembly.Element` (struct)
- `W3C.WebAssembly.Element.Mode` (enum)
- `W3C.WebAssembly.Error` (enum)
- `W3C.WebAssembly.Export` (struct)
- `W3C.WebAssembly.Export.Kind` (enum)
- `W3C.WebAssembly.Function` (struct)
- `W3C.WebAssembly.Global` (struct)
- `W3C.WebAssembly.Global.Kind` (struct)
- `W3C.WebAssembly.Import` (struct)
- `W3C.WebAssembly.Import.Kind` (enum)
- `W3C.WebAssembly.Instruction` (enum)
- `W3C.WebAssembly.Instruction.Address` (struct)
- `W3C.WebAssembly.Instruction.Block` (enum)
- `W3C.WebAssembly.Instruction.Load` (enum)
- `W3C.WebAssembly.Instruction.Numeric` (enum)
- `W3C.WebAssembly.Instruction.Saturating` (enum)
- `W3C.WebAssembly.Instruction.Store` (enum)
- `W3C.WebAssembly.Limits` (struct)
- `W3C.WebAssembly.Module` (struct)
- `W3C.WebAssembly.Section` (struct)
- `W3C.WebAssembly.Signature` (struct)
- `W3C.WebAssembly.Table` (struct)
- `W3C.WebAssembly.Value` (enum)
