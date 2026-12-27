#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import String
    import Tagged
    import Testing

    private enum Label {}

    extension Allocations {
        @Test
        func `String.init(ascii:)`() {
            Self.record("String.init(ascii:)", expected: 1) {
                do throws(String::String.Error) { Benchmark.consume(try String::String(ascii: "a")) } catch { Issue.record(error) }
            }
        }

        @Test
        func `Tagged.init(ascii:)`() {
            Self.record("Tagged.init(ascii:)", expected: 1) {
                do throws(String::String.Error) { Benchmark.consume(try Tagged<Label, String::String>(ascii: "a")) } catch { Issue.record(error) }
            }
        }

        @Test
        func `reading a string makes no copy`() throws {
            let string = try String::String(ascii: "a")
            Self.record("String.count", expected: 0) {
                Benchmark.consume(string.count)
            }
            Self.record("String.withUnsafePointer(_:)", expected: 0) {
                Benchmark.consume(unsafe string.withUnsafePointer { unsafe $0.pointee })
            }
            Self.record("String.withUnsafeBufferPointer(_:)", expected: 0) {
                Benchmark.consume(unsafe string.withUnsafeBufferPointer { unsafe $0.count })
            }
        }

        @Test
        func `reading a tagged string makes no copy`() throws {
            let string = try Tagged<Label, String::String>(ascii: "a")
            Self.record("Tagged.count", expected: 0) {
                Benchmark.consume(string.count)
            }
            Self.record("Tagged.withUnsafeBufferPointer(_:)", expected: 0) {
                Benchmark.consume(unsafe string.withUnsafeBufferPointer { unsafe $0.count })
            }
        }

        @Test
        func `copying a view or a span makes the one buffer`() throws {
            let string = try String::String(ascii: "a")
            Self.record("String.init(copying:)", expected: 1) {
                Benchmark.consume(String::String(copying: string.view))
            }
            Self.record("String.init(_: Span<Char>)", expected: 1) {
                do throws(String::String.Error) {
                    Benchmark.consume(try String::String(string.span))
                } catch {
                    Issue.record(error)
                }
            }
        }
    }
#endif
