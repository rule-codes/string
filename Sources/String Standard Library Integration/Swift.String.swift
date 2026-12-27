public import String

extension Swift.String {

    #if os(Windows)
        @inlinable
        internal var nativeUnits: UTF16View { utf16 }
    #else
        @inlinable
        internal var nativeUnits: UTF8View { utf8 }
    #endif
}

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
    public init(_ string: borrowing String::String) {
        self.init(string.view)
    }
}

extension Swift.String {

    @inlinable
    public func borrow<R: ~Copyable, E: Swift::Error>(
        _ body: (borrowing String::String.Borrowed) throws(E) -> R
    ) throws(E) -> R {
        let units = nativeUnits
        let count = units.count
        return try withUnsafeTemporaryAllocation(
            of: String::String.Char.self,
            capacity: count + 1
        ) { buffer throws(E) -> R in
            guard let start = buffer.baseAddress else {
                preconditionFailure("Swift.String.borrow(_:): a buffer of at least one code unit has an address")
            }
            unsafe units.initialize(start)
            unsafe (start + count).initialize(to: String::String.terminator)
            let view = unsafe String::String.Borrowed(
                UnsafePointer(start),
                count: Cardinal(UInt(bitPattern: count))
            )
            return try body(view)
        }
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

    @inlinable
    public static func strict(utf8 bytes: [UInt8]) -> Swift::String? {
        Swift::String(validating: bytes, as: UTF8.self)
    }

    @inlinable
    public static func strict(utf16 codeUnits: [UInt16]) -> Swift::String? {
        guard
            UTF16.transcodedLength(
                of: codeUnits.makeIterator(),
                decodedAs: UTF16.self,
                repairingIllFormedSequences: false
            ) != nil
        else { return nil }
        return Self.lossy(utf16: codeUnits)
    }

    @inlinable
    public static func lossy(utf16 codeUnits: [UInt16]) -> Swift::String {
        Swift::String(decoding: codeUnits, as: UTF16.self)
    }
}
