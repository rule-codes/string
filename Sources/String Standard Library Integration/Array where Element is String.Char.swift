public import String

extension Array where Element == String::String.Char {

    @inlinable
    public var utf8Bytes: [UInt8] {
        #if os(Windows)
            [UInt8](Swift::String(decoding: self, as: UTF16.self).utf8)
        #else
            self
        #endif
    }

    @inlinable
    public func transcode<Buffer: RangeReplaceableCollection>(
        into buffer: inout Buffer
    ) where Buffer.Element == UInt8 {
        #if os(Windows)
            buffer.append(contentsOf: Swift::String(decoding: self, as: UTF16.self).utf8)
        #else
            buffer.append(contentsOf: self)
        #endif
    }
}

extension Array where Element == String::String.Char {

    @usableFromInline
    internal func hexadecimal(digits: [UInt8]) -> Swift::String {
        #if os(Windows)
            let shifts: [String::String.Char] = [12, 8, 4, 0]
        #else
            let shifts: [String::String.Char] = [4, 0]
        #endif
        var result: [UInt8] = []
        result.reserveCapacity(count * shifts.count)
        for unit in self {
            for shift in shifts {
                result.append(digits[Int((unit >> shift) & 0xF)])
            }
        }
        return Swift::String(decoding: result, as: UTF8.self)
    }
}
