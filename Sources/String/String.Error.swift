extension String {

    public enum Error: Swift::Error, Equatable {

        case terminator(index: Int)

        case notASCII(byte: UInt8, index: Int)
    }
}
