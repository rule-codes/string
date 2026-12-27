import String_Standard_Library_Integration
import Testing
import String

@Suite
struct `Swift.String Tests` {
    struct Failure: Swift::Error, Equatable {}

    static let texts = ["", "a", "Aé😀", Swift::String(repeating: "é", count: 4096)]

    @Test(arguments: Self.texts)
    func `an owned string holds every code unit and its terminator`(_ text: Swift::String) {
        let string = String::String(text)
        #if os(Windows)
            #expect(string.count == text.utf16.count)
        #else
            #expect(string.count == text.utf8.count)
        #endif
        #expect(Swift::String(string) == text)
    }

    @Test(arguments: Self.texts)
    func `a borrowed view holds every code unit and its terminator`(_ text: Swift::String) {
        let copy = text.borrow { view in Swift::String(view) }
        #expect(copy == text)
    }

    @Test
    func `an error of the body reaches the caller`() {
        #expect(throws: Failure()) {
            try "a".borrow { _ throws(Failure) -> Int in throw Failure() }
        }
    }

    @Test
    func `lossyUTF16 decodes basic multilingual plane text`() {
        let units: [UInt16] = [0x0048, 0x0069]
        #expect(Swift::String.lossy(utf16: units) == "Hi")
    }

    @Test
    func `lossyUTF16 combines surrogate pairs into supplementary scalars`() {
        let units: [UInt16] = [0xD83C, 0xDF89]
        #expect(Swift::String.lossy(utf16: units) == "🎉")
    }

    @Test
    func `lossyUTF16 round-trips mixed BMP and supplementary text`() {
        let original = "path/🎉/日本語/👨‍👩‍👧‍👦"
        let units = Array(original.utf16)
        #expect(Swift::String.lossy(utf16: units) == original)
    }

    @Test
    func `lossyUTF16 replaces a lone high surrogate with U+FFFD instead of dropping it`() {
        let units: [UInt16] = [0x0041, 0xD800, 0x0042]
        #expect(Swift::String.lossy(utf16: units) == "A\u{FFFD}B")
    }

    @Test
    func `lossyUTF16 replaces a lone low surrogate with U+FFFD instead of dropping it`() {
        let units: [UInt16] = [0xDC00]
        #expect(Swift::String.lossy(utf16: units) == "\u{FFFD}")
    }

    @Test
    func `lossyUTF16 honors the full count including interior NUL`() {
        let units: [UInt16] = [0x0048, 0x0000, 0x0049]
        let decoded = Swift::String.lossy(utf16: units)

        #expect(decoded.utf8.count == 3)
        #expect(decoded == "H\u{0}I")
    }

    @Test
    func `lossyUTF16 of empty input is the empty string`() {
        #expect(Swift::String.lossy(utf16: []).isEmpty)
    }

    @Test
    func `platform native code units decode strictly and lossily`() {
        #if os(Windows)
            let units = "Aé".utf16.map { $0 }
        #else
            let units = "Aé".utf8.map { $0 }
        #endif
        #expect(Swift::String.strict(platformNative: units) == "Aé")
        #expect(Swift::String.lossy(platformNative: units) == "Aé")
    }

    @Test
    func `code units are appended to a buffer as UTF-8`() {
        #if os(Windows)
            let units = "Aé".utf16.map { $0 }
        #else
            let units = "Aé".utf8.map { $0 }
        #endif
        var buffer: [UInt8] = [0x3E]
        units.transcode(into: &buffer)
        #expect(units.utf8Bytes == [UInt8]("Aé".utf8))
        #expect(buffer == [UInt8](">Aé".utf8))
    }

    @Test
    func `a span of bytes becomes a string only when it is UTF-8`() throws {
        let valid = [UInt8]("Aé".utf8)
        #expect(try Swift::String(valid.span) == "Aé")
        let invalid: [UInt8] = [0xFF]
        #expect(throws: UTF8.ValidationError.self) {
            try Swift::String(invalid.span)
        }
    }
}
