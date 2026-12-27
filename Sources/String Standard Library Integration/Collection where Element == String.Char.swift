public import String

extension Collection where Element == String::String.Char {

    @unsafe
    @inlinable
    internal func initialize(_ start: UnsafeMutablePointer<Element>) {
        _ = unsafe UnsafeMutableBufferPointer(start: start, count: count).initialize(fromContentsOf: self)
    }
}
