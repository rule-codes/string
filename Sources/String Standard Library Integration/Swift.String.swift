public import String

extension Swift.String {

    @inlinable
    public init(_ view: borrowing String::String.Borrowed) {
        #if os(Windows)
            let units = unsafe Array(UnsafeBufferPointer(start: view.pointer, count: view.count))
            self = Swift::String.lossy(utf16: units)
        #else
            self = unsafe Swift::String(cString: view.pointer)
        #endif
    }

    @inlinable
    public init(_ owned: consuming String::String) {
        self.init(owned.view)
    }
}

extension Swift.String {

    /// Calls `body` with a borrowed, null-terminated copy of the string's platform-native code units.
    @inlinable
    public func borrow<R: ~Copyable, E: Swift::Error>(
        _ body: (borrowing String::String.Borrowed) throws(E) -> R
    ) throws(E) -> R {
        #if os(Windows)
            let units = Array(self.utf16)
        #else
            let units = Array(self.utf8)
        #endif
        let buffer = UnsafeMutablePointer<String::String.Char>.allocate(
            capacity: units.count + 1
        )
        defer { unsafe buffer.deallocate() }
        for (i, unit) in units.enumerated() {
            unsafe (buffer[i] = unit)
        }
        unsafe (buffer[units.count] = 0)
        let view = unsafe String::String.Borrowed(UnsafePointer(buffer), count: Cardinal(UInt(units.count)))
        return try body(view)
    }

    @available(*, deprecated, renamed: "borrow(_:)")
    @inlinable
    public func withPrimitivesView<R: ~Copyable, E: Swift::Error>(
        _ body: (borrowing String::String.Borrowed) throws(E) -> R
    ) throws(E) -> R {
        try borrow(body)
    }
}

extension Swift.String {

    @inlinable
    public static func strict(
        platformNative codeUnits: [String::String.Char]
    ) -> Swift::String? {
        #if os(Windows)
            Self.strict(utf16: codeUnits)
        #else
            Self.strict(utf8: codeUnits)
        #endif
    }

    @inlinable
    public static func lossy(
        platformNative codeUnits: [String::String.Char]
    ) -> Swift::String {
        #if os(Windows)
            Self.lossy(utf16: codeUnits)
        #else
            Swift::String(decoding: codeUnits, as: UTF8.self)
        #endif
    }
}

extension Swift.String {

    @inlinable
    public init(_ span: Swift::Span<UInt8>) throws(UTF8.ValidationError) {
        self = Swift::String(copying: try UTF8Span(validating: span))
    }
}

extension Swift.String {

    /// The string `bytes` encode in UTF-8, or `nil` when they are not valid UTF-8.
    @inlinable
    public static func strict(utf8 bytes: [UInt8]) -> Swift::String? {
        var utf8 = UTF8()
        var iterator = bytes.makeIterator()
        var scalars: [Unicode.Scalar] = []
        scalars.reserveCapacity(bytes.count)

        while true {
            switch utf8.decode(&iterator) {
            case .scalarValue(let scalar):
                scalars.append(scalar)

            case .emptyInput:
                return Swift::String(Self.UnicodeScalarView(scalars))

            case .error:
                return nil
            }
        }
    }

    /// The string `codeUnits` encode in UTF-16, or `nil` when they are not valid UTF-16.
    @inlinable
    public static func strict(utf16 codeUnits: [UInt16]) -> Swift::String? {
        var utf16 = UTF16()
        var iterator = codeUnits.makeIterator()
        var scalars: [Unicode.Scalar] = []
        scalars.reserveCapacity(codeUnits.count)

        while true {
            switch utf16.decode(&iterator) {
            case .scalarValue(let scalar):
                scalars.append(scalar)

            case .emptyInput:
                return Swift::String(Self.UnicodeScalarView(scalars))

            case .error:
                return nil
            }
        }
    }

    /// The string `codeUnits` encode in UTF-16, each ill-formed sequence replaced by U+FFFD.
    @inlinable
    public static func lossy(utf16 codeUnits: [UInt16]) -> Swift::String {
        Swift::String(decoding: codeUnits, as: UTF16.self)
    }

    @available(*, deprecated, renamed: "strict(utf8:)")
    @inlinable
    public static func strictUTF8(_ bytes: [UInt8]) -> Swift::String? {
        strict(utf8: bytes)
    }

    @available(*, deprecated, renamed: "strict(utf16:)")
    @inlinable
    public static func strictUTF16(_ codeUnits: [UInt16]) -> Swift::String? {
        strict(utf16: codeUnits)
    }

    @available(*, deprecated, renamed: "lossy(utf16:)")
    @inlinable
    public static func lossyUTF16(_ codeUnits: [UInt16]) -> Swift::String {
        lossy(utf16: codeUnits)
    }
}
