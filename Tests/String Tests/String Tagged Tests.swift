import Span
import String
import Tagged
import Testing

enum `String Tagged Tests` {}

extension `String Tagged Tests` {
    @Suite
    struct `Tagged strings` {

        private enum Name {}
        private enum Copy {}

        @Test
        func `tagged strings vend borrowed and span views`() throws {
            let name = try Tagged<Name, String>(ascii: "swift")

            #expect(name.count == 5)
            #expect(name.view.count == 5)
            #expect(name.span.count == 5)
            #expect(name.span[0] == 115)
            #expect(name.span[4] == 116)
            #expect(elementCount(name) == 5)
        }

        @Test
        func `tagged strings copy borrowed storage across tags`() throws {
            let source = try Tagged<Name, String>(ascii: "tag")
            let copy = Tagged<Copy, String>(copying: source.view)

            #expect(copy.count == 3)
            #expect(copy.span[0] == 116)
            #expect(copy.span[1] == 97)
            #expect(copy.span[2] == 103)
        }

        @Test
        func `the terminator and the length of a pointer are those of a string`() throws {
            let name = try Tagged<Name, String>(ascii: "swift")

            #expect(Tagged<Name, String>.terminator == String.terminator)
            let count = unsafe name.withUnsafeBufferPointer { buffer in
                unsafe buffer.baseAddress.map { unsafe Tagged<Name, String>.count(of: $0) }
            }
            #expect(count == Cardinal(5 as UInt))
        }

        @Test
        func `a buffer adopted by a tagged string is handed back by take`() {
            let buffer = UnsafeMutablePointer<String.Char>.allocate(capacity: 3)
            unsafe buffer.initialize(from: [String.Char(0x68), String.Char(0x69), String.terminator], count: 3)

            let adopted = unsafe Tagged<Name, String>(adopting: buffer, count: Cardinal(2 as UInt))
            #expect(adopted.count == 2)

            let taken = unsafe adopted.take()
            defer { unsafe taken.pointer.deallocate() }
            #expect(unsafe taken.count == 2)
            #expect(unsafe taken.pointer == buffer)
        }

        private func elementCount<S: __Span.`Protocol` & ~Copyable>(_ source: borrowing S) -> Int
        where S.Element == String.Char {
            source.span.count
        }
    }
}
