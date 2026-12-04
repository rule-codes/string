public import String

extension Array where Element == String::String.Char {

    /// The UTF-8 encoding of the platform-native code units.
    @inlinable
    public var utf8Bytes: [UInt8] {
        #if os(Windows)
            [UInt8](Swift::String(decoding: self, as: UTF16.self).utf8)
        #else
            self
        #endif
    }

    /// Appends the UTF-8 encoding of the platform-native code units to `buffer`.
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

    @available(*, deprecated, renamed: "transcode(into:)")
    @inlinable
    public func appendUTF8<Buffer: RangeReplaceableCollection>(
        into buffer: inout Buffer
    ) where Buffer.Element == UInt8 {
        transcode(into: &buffer)
    }
}

extension Array where Element == String::String.Char {

    /// The platform-native code units as hexadecimal digits, from the 16 digits in `digits`: two for each
    /// UTF-8 code unit, four for each UTF-16 code unit.
    @inlinable
    package func hexadecimal(digits: [UInt8]) -> Swift::String {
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

    @available(*, deprecated, message: "rewrite: hexadecimal(), from the product String ASCII with the trait ASCII")
    @inlinable
    public func platformNativeHex() -> Swift::String {
        hexadecimal(digits: Array("0123456789ABCDEF".utf8))
    }

    @available(
        *,
        deprecated,
        message: "rewrite: hexadecimal(case: $0 ? .upper : .lower), from the product String ASCII with the trait ASCII"
    )
    @inlinable
    public func platformNativeHex(uppercase: Bool) -> Swift::String {
        hexadecimal(digits: Array((uppercase ? "0123456789ABCDEF" : "0123456789abcdef").utf8))
    }
}
