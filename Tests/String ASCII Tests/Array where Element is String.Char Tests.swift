#if ASCII
    import ASCII
    import ASCII_Grammar
    import String
    import String_ASCII
    import Testing

    enum `Array where Element is String.Char Tests` {}

    extension `Array where Element is String.Char Tests` {
        @Suite
        struct Hexadecimal {

            @Test
            func `upper and lower case give the digits of every code unit`() {
                let units: [String::String.Char] = [0x00, 0x0F, 0x7A, 0xA5, 0xFF]
                #if os(Windows)
                    #expect(units.hexadecimal() == "0000000F007A00A500FF")
                    #expect(units.hexadecimal(case: .lower) == "0000000f007a00a500ff")
                #else
                    #expect(units.hexadecimal() == "000F7AA5FF")
                    #expect(units.hexadecimal(case: .lower) == "000f7aa5ff")
                #endif
            }

            @Test
            func `lower case matches ASCII's hexadecimal serializer`() {
                let serializer = ASCII.Hexadecimal.Serializer<String::String.Char>()
                let values: [String::String.Char] = [
                    0x0, 0x1, 0x2, 0x3, 0x4, 0x5, 0x6, 0x7, 0x8, 0x9, 0xA, 0xB, 0xC, 0xD, 0xE, 0xF,
                ]
                var codes: [ASCII.Code] = []
                values.forEach { serializer.serialize($0, into: &codes) }
                let digits = Swift::String(decoding: codes.map { $0.underlying }, as: UTF8.self)
                #expect(digits == "0123456789abcdef")
                #expect(values.hexadecimal(case: .lower).filter { $0 != "0" } == digits.filter { $0 != "0" })
            }

            @Test
            func `an empty array gives an empty string`() {
                #expect([String::String.Char]().hexadecimal().isEmpty)
            }
        }
    }
#endif
