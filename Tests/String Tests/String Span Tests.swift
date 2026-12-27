import Span
import String
import Testing

enum `String Span Tests` {}

extension `String Span Tests` {
    @Suite
    struct `String × Span` {

        static func count<R: Span.`Protocol` & ~Copyable>(
            _ region: borrowing R
        ) -> Int {
            region.span.count
        }

        @Test
        func `String satisfies Span Protocol`() throws {
            let value = try String(ascii: "hello")
            #expect(Self.count(value) == 5)
        }

        @Test
        func `String span exposes its code units`() throws {
            let value = try String(ascii: "span")
            let span = value.span

            #expect(span.count == 4)
            #expect(span[0] == String.Char(115))
            #expect(span[3] == String.Char(110))
        }
    }
}
