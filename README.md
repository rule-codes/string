# string

Use this package when you need to own, borrow or hand over a null-terminated platform string, the buffer a C or system API reads or returns: UTF-8 bytes on every platform except Windows, where it is UTF-16 code units.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/string", branch: "main")`
- `.product(name: "String", package: "string")`
- `.product(name: "String Standard Library Integration", package: "string")`
- `.product(name: "String ASCII", package: "string")`, which needs `traits: ["ASCII"]` on the `.package` line
- `.product(name: "String Test Support", package: "string")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `String` (library)
- `String Standard Library Integration` (library)
- `String ASCII` (library)
- `String Test Support` (library)

## Traits

- `ASCII`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### String

- `String` (struct)
- `String.Borrowed` (struct)
- `String.Char` (typealias)
- `String.CodeUnit` (typealias)
- `String.Codec` (typealias)
- `String.Error` (enum)
- `Tagged.CodeUnit` (typealias)

### String_Test_Support

- `String.Borrowed.Laws` (enum)

## Laws

- `String.Borrowed.Laws.count(_:)`
- `String.Borrowed.Laws.span(_:)`
- `String.Borrowed.Laws.termination(_:)`
