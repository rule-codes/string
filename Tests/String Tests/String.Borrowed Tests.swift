import String
import String_Test_Support
import Testing

enum `String.Borrowed Tests` {}

extension `String.Borrowed Tests` {
    @Suite
    struct `String.Borrowed laws` {

        @Test
        func `a view of a string holds every law`() {
            for literal: StaticString in ["", "a", "hello world"] {
                let value = String(ascii: literal)
                let termination = String.Borrowed.Laws.termination(value.view)
                let count = String.Borrowed.Laws.count(value.view)
                let span = String.Borrowed.Laws.span(value.view)
                #expect(termination && count && span)
            }
        }

        @Test
        func `a terminated pointer is borrowed with the count before its terminator`() {
            let value = String(ascii: "abc")
            unsafe value.withUnsafePointer { pointer in
                let view = unsafe String.Borrowed(pointer)
                let count = view.count
                let termination = String.Borrowed.Laws.termination(view)
                let counted = String.Borrowed.Laws.count(view)
                #expect(count == 3 && termination && counted)
            }
        }

        @Test
        func `a view lends the pointer it borrows`() {
            let value = String(ascii: "abc")
            let view = value.view
            let same = unsafe view.withUnsafePointer { pointer in unsafe pointer == view.pointer }
            #expect(same)
        }

        @Test(.timeLimit(.minutes(1)))
        func `a count that misses the terminator traps`() async {
            await #expect(processExitsWith: .failure) {
                let buffer = UnsafeMutablePointer<String.Char>.allocate(capacity: 3)
                unsafe buffer.initialize(
                    from: [String.Char(0x61), String.Char(0x62), String.terminator],
                    count: 3
                )
                let view = unsafe String.Borrowed(UnsafePointer(buffer), count: Cardinal.one)
                _ = view.count
            }
        }
    }
}
