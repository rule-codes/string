import Standard_Library_Extensions_Test_Support
import String
import Testing

enum `String Edge Case Tests` {}

extension `String Edge Case Tests` {
    @Suite
    struct `String edge cases` {

        static func codeUnits(_ value: borrowing String) -> [String.Char] {
            unsafe value.withUnsafeBufferPointer { buffer in unsafe Array(buffer) }
        }

        static func terminator(of value: borrowing String) -> String.Char {
            unsafe value.withUnsafePointer { pointer in unsafe pointer[value.count] }
        }

        static func scalar<Literal: ExpressibleByUnicodeScalarLiteral>(
            _: Literal.Type = Literal.self
        ) -> Literal {
            "a"
        }

        @Test
        func `the empty literal has no code units and is still terminated`() throws {
            let value = try String(ascii: "")
            #expect(value.count == 0)
            #expect(value.span.count == 0)
            #expect(Self.codeUnits(value).isEmpty)
            #expect(Self.terminator(of: value) == String.terminator)
        }

        @Test
        func `copying a borrowed view reproduces the code units and terminates them`() throws {
            let original = try String(ascii: "hello world")
            let copy = String(copying: original.view)
            #expect(copy.count == original.count)
            #expect(Self.codeUnits(copy) == Self.codeUnits(original))
            #expect(Self.terminator(of: copy) == String.terminator)
        }

        @Test
        func `copying an empty view yields an empty terminated string`() throws {
            let original = try String(ascii: "")
            let copy = String(copying: original.view)
            #expect(copy.count == 0)
            #expect(Self.terminator(of: copy) == String.terminator)
        }

        @Test
        func `a string rebuilt from a span equals its source`() throws {
            let original = try String(ascii: "span")
            let rebuilt = try String(original.span)
            #expect(Self.codeUnits(rebuilt) == [0x73, 0x70, 0x61, 0x6E] as [String.Char])
            #expect(Self.terminator(of: rebuilt) == String.terminator)
        }

        @Test
        func `taking the buffer hands over the code units and the terminator`() throws {
            let taken = try unsafe String(ascii: "take").take()
            #expect(unsafe taken.count == 4)
            let codeUnits = unsafe Array(UnsafeBufferPointer(start: taken.pointer, count: taken.count))
            #expect(codeUnits == [0x74, 0x61, 0x6B, 0x65] as [String.Char])
            #expect(unsafe taken.pointer[taken.count] == String.terminator)
            unsafe taken.pointer.deallocate()
        }

        @Test
        func `adopting a terminated buffer reports its length without the terminator`() {
            let buffer = UnsafeMutablePointer<String.Char>.allocate(capacity: 3)
            unsafe buffer.initialize(from: [String.Char(0x68), String.Char(0x69), String.terminator], count: 3)
            let adopted = unsafe String(adopting: buffer, count: 2)
            #expect(adopted.count == 2)
            #expect(Self.codeUnits(adopted) == [0x68, 0x69])
        }

        @Test
        func `a buffer that text fills hands back every unit it was given`() throws {
            for literal: StaticString in ["", "a", "hello"] {
                let taken = unsafe try String(ascii: literal).take()
                defer { unsafe taken.pointer.deallocate() }
                #expect(unsafe taken.count == literal.utf8CodeUnitCount)
                #expect(unsafe taken.pointer[taken.count] == String.terminator)
            }
        }

        @Test
        func `a span with an interior NUL code unit is rejected at its index`() {
            let units: [String.Char] = [0x61, String.terminator, 0x62]
            #expect(throws: String.Error.terminator(index: 1)) {
                _ = try String(units.span)
            }
        }

        @Test
        func `copying a view with an interior NUL code unit keeps every unit`() {
            let units: [String.Char] = [0x61, String.terminator, 0x62, String.terminator]
            units.withUnsafeBufferPointer { buffer in
                guard let start = buffer.baseAddress else { return }
                let copy = unsafe String(copying: String.Borrowed(start, count: Cardinal(3)))
                #expect(Self.codeUnits(copy) == [0x61, String.terminator, 0x62])
            }
        }

        @Test
        func `an ascii literal with an interior NUL code unit is rejected at its index`() {
            #expect(throws: String.Error.terminator(index: 1)) {
                _ = try String(ascii: "a\0b")
            }
        }

        @Test
        func `an ascii literal with another byte is rejected at its index`() {
            #expect(throws: String.Error.notASCII(byte: 0xC3, index: 1)) {
                _ = try String(ascii: "aé")
            }
            #expect(throws: String.Error.notASCII(byte: 0xC2, index: 0)) {
                _ = try String(ascii: "\u{80}")
            }
        }

        @Test
        func `the last ASCII code is accepted`() throws {
            let value = try String(ascii: "\u{7F}")
            #expect(Self.codeUnits(value) == [0x7F])
        }

        @Test
        func `a literal stored as one scalar is copied like any other`() throws {
            let literal: StaticString = Self.scalar()
            try #require(!literal.hasPointerRepresentation)
            let value = try String(ascii: literal)
            #expect(Self.codeUnits(value) == [0x61])
        }

        @Test
        func `an adopted buffer keeps its address`() {
            let buffer = UnsafeMutablePointer<String.Char>.allocate(capacity: 2)
            unsafe buffer.initialize(from: [String.Char(0x61), String.terminator], count: 2)
            let adopted = unsafe String(adopting: buffer, count: .one)
            #expect(unsafe adopted.unsafeBaseAddress == UnsafePointer(buffer))
        }

        @Test
        func `adopting a lone terminator gives the empty string`() {
            let buffer = UnsafeMutablePointer<String.Char>.allocate(capacity: 1)
            unsafe buffer.initialize(to: String.terminator)
            let adopted = unsafe String(adopting: buffer, count: .zero)
            #expect(adopted.count == 0)
            #expect(Self.terminator(of: adopted) == String.terminator)
        }

        @Test(.hang)
        func `adopting a buffer without its terminator stops the process`() async {
            await #expect(processExitsWith: .failure) {
                let buffer = UnsafeMutablePointer<String.Char>.allocate(capacity: 2)
                unsafe buffer.initialize(repeating: 0x61, count: 2)
                _ = unsafe String(adopting: buffer, count: Cardinal.one)
            }
        }
    }
}
