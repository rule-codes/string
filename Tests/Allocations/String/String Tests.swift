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
    }
#endif
