public import String

extension String::String {

    @inlinable
    public init(_ string: Swift::String) {
        #if os(Windows)
            let units = string.utf16
        #else
            let units = string.utf8
        #endif
        let count = units.count
        let buffer = UnsafeMutablePointer<String::String.Char>.allocate(capacity: count + 1)
        _ = unsafe UnsafeMutableBufferPointer(start: buffer, count: count).initialize(fromContentsOf: units)
        unsafe (buffer + count).initialize(to: 0)
        unsafe self.init(adopting: buffer, count: Cardinal(UInt(count)))
    }
}
