#if ASCII
    public import ASCII
    public import String

    extension Array where Element == String::String.Char {

        @inlinable
        public func hexadecimal(case: ASCII.Case = .upper) -> Swift::String {
            #if os(Windows)
                let shifts: [String::String.Char] = [12, 8, 4, 0]
            #else
                let shifts: [String::String.Char] = [4, 0]
            #endif
            var result = ""
            result.reserveCapacity(count * shifts.count)
            for unit in self {
                for shift in shifts {
                    let nibble = UInt8((unit >> shift) & 0xF)
                    if let digit = ASCII.Hexadecimal.code(nibble, case: `case`) {
                        result.unicodeScalars.append(Unicode.Scalar(digit.underlying))
                    }
                }
            }
            return result
        }
    }
#endif
