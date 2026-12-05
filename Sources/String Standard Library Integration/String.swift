public import String

extension String::String {

    @inlinable
    public init(_ string: Swift::String) {
        #if os(Windows)
            let units = Array(string.utf16)
        #else
            let units = Array(string.utf8)
        #endif
        let buffer = UnsafeMutablePointer<String::String.Char>.allocate(
            capacity: units.count + 1
        )
        for (i, unit) in units.enumerated() {
            unsafe (buffer[i] = unit)
        }
        unsafe (buffer[units.count] = 0)
        unsafe self.init(adopting: buffer, count: Cardinal(UInt(units.count)))
    }
}
