extension String {

    public enum Error: Swift::Error, Hashable {

        case terminator(index: Int)

        case notASCII(byte: UInt8, index: Int)
    }
}
