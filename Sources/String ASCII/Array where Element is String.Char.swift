#if ASCII
    public import ASCII
    public import String
    public import String_Standard_Library_Integration

    extension Array where Element == String::String.Char {

        /// The platform-native code units as hexadecimal digits in `case`: two for each UTF-8 code unit, four
        /// for each UTF-16 code unit.
        @inlinable
        public func hexadecimal(case: ASCII.Case = .upper) -> Swift::String {
            switch `case` {
            case .upper: hexadecimal(digits: Array("0123456789ABCDEF".utf8))
            case .lower: hexadecimal(digits: Array("0123456789abcdef".utf8))
            }
        }
    }
#endif
