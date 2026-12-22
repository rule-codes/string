#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import String
    import String_Standard_Library_Integration
    import Testing

    extension Allocations {
        @Test
        func `String::String.init(_:)`() {
            let text = "a"
            Self.record("String::String.init(_:)", expected: 1) {
                Benchmark.consume(String::String(text))
            }
        }
    }
#endif
