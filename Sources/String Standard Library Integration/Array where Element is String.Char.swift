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
