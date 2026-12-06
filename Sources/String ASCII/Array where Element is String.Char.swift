#if ASCII
    public import ASCII
    public import String

    extension Array where Element == String::String.Char {

        /// The platform-native code units as hexadecimal digits in `case`: two for each UTF-8 code unit, four
        /// for each UTF-16 code unit.
        @inlinable
        public func hexadecimal(case: ASCII.Case = .upper) -> Swift::String {
            let digits: [UInt8] =
                switch `case` {
                case .upper: [UInt8]("0123456789ABCDEF".utf8)
                case .lower: [UInt8]("0123456789abcdef".utf8)
                }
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
#endif
