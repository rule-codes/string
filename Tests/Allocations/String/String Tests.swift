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
                Benchmark.consume(String::String(ascii: "a"))
            }
        }

        @Test
        func `Tagged.init(ascii:)`() {
            Self.record("Tagged.init(ascii:)", expected: 1) {
                Benchmark.consume(Tagged<Label, String::String>(ascii: "a"))
            }
        }
    }
#endif
