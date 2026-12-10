public import Memory
public import Span

@safe
@frozen public struct String: ~Copyable, Sendable {

    @usableFromInline
    internal let _storage: Memory.Heap
}

extension String {

    @inlinable
    public var count: Int {
        let byteCount = Int(bitPattern: _storage.capacity)
        return byteCount / MemoryLayout<Char>.stride
    }
}

extension String {

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: a C call hands over a terminated buffer it allocated; adopting it is the point.
    public init(adopting pointer: UnsafeMutablePointer<String.Char>, count: Cardinal) {
        #if DEBUG
            precondition(
                unsafe pointer[Int(bitPattern: count)] == Self.terminator,
                "String: adopted buffer must be null-terminated"
            )
        #endif
        unsafe self._storage = Memory.Heap(
            adopting: UnsafeMutableRawPointer(pointer),
            capacity: Memory.Address.Count(UInt(bitPattern: Int(bitPattern: count)) * UInt(MemoryLayout<Char>.stride))
        )
    }

    @_disfavoredOverload
    @available(*, deprecated, message: "rewrite: String.init(adopting: $0, count: Cardinal(UInt($1)))")
    @inlinable
    public init(adopting pointer: UnsafeMutablePointer<String.Char>, count: Int) {
        unsafe self.init(adopting: pointer, count: Cardinal(UInt(count)))
    }

    @inlinable
    public init(copying view: borrowing String.Borrowed) {
        let length = view.count
        let buffer = UnsafeMutablePointer<String.Char>.allocate(capacity: length + 1)
        for i in 0..<length {
            let unit = unsafe view.pointer[i]
            precondition(
                unit != Self.terminator,
                "String.init(copying:): contents contain a NUL code unit at index \(i)"
            )
            (unsafe buffer)[i] = unit
        }
        (unsafe buffer)[length] = Self.terminator
        unsafe self._storage = Memory.Heap(
            adopting: UnsafeMutableRawPointer(buffer),
            capacity: Memory.Address.Count(UInt(length) * UInt(MemoryLayout<Char>.stride))
        )
    }

    @inlinable
    public init(_ span: Swift::Span<Char>) {
        let length = span.count
        let buffer = UnsafeMutablePointer<Char>.allocate(capacity: length + 1)
        for i in 0..<length {
            let unit = span[i]
            precondition(
                unit != Self.terminator,
                "String.init(_:): contents contain a NUL code unit at index \(i)"
            )
            (unsafe buffer)[i] = unit
        }
        (unsafe buffer)[length] = Self.terminator
        unsafe self._storage = Memory.Heap(
            adopting: UnsafeMutableRawPointer(buffer),
            capacity: Memory.Address.Count(UInt(length) * UInt(MemoryLayout<Char>.stride))
        )
    }

    @inlinable
    public init(ascii literal: StaticString) {
        let length = literal.utf8CodeUnitCount
        let buffer = UnsafeMutablePointer<String.Char>.allocate(capacity: length + 1)
        literal.withUTF8Buffer { utf8 in
            for i in 0..<length {
                let byte = unsafe utf8[i]
                precondition(
                    byte < 0x80,
                    "String.init(ascii:): literal contains non-ASCII byte 0x\(Swift::String(byte, radix: 16, uppercase: true)) at index \(i)"
                )
                precondition(
                    byte != 0,
                    "String.init(ascii:): literal contains a NUL code unit at index \(i)"
                )
                (unsafe buffer)[i] = Self.Char(byte)
            }
        }
        (unsafe buffer)[length] = Self.terminator
        unsafe self._storage = Memory.Heap(
            adopting: UnsafeMutableRawPointer(buffer),
            capacity: Memory.Address.Count(UInt(length) * UInt(MemoryLayout<Char>.stride))
        )
    }

}

extension String {

    @unsafe
    @inlinable
    package var _base: UnsafePointer<Char> {

        unsafe UnsafePointer(UnsafeRawPointer(_storage.base).assumingMemoryBound(to: Char.self))
    }

    @unsafe
    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: a C call takes the terminated pointer; span gives the safe form.
    public borrowing func withUnsafePointer<R: ~Copyable, E: Swift::Error>(
        _ body: (UnsafePointer<String.Char>) throws(E) -> R
    ) throws(E) -> R {
        try unsafe body(_base)
    }

    @unsafe
    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: a C call takes the terminated pointer; span gives the safe form.
    public var unsafeBaseAddress: UnsafePointer<String.Char> {
        unsafe _base
    }

    @inlinable
    public var view: String.Borrowed {
        @_lifetime(borrow self) borrowing get {
            let view = unsafe Self.Borrowed(_base, count: Cardinal(UInt(count)))
            return unsafe _overrideLifetime(view, borrowing: self)
        }
    }

    @inlinable
    public var span: Swift::Span<String.Char> {
        @_lifetime(borrow self) borrowing get {
            let s = unsafe Swift::Span(_unsafeStart: _base, count: count)
            return unsafe _overrideLifetime(s, borrowing: self)
        }
    }
}

extension String {

    @unsafe
    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: the buffer leaves as the terminated pointer a C call frees; giving it up is the point.
    public consuming func take() -> (pointer: UnsafeMutablePointer<String.Char>, count: Int) {

        let (raw, byteCapacity) = unsafe _storage.take()
        let byteCount = Int(bitPattern: byteCapacity)
        return unsafe (
            raw.assumingMemoryBound(to: Char.self),
            byteCount / MemoryLayout<Char>.stride
        )
    }
}

extension String: Span.`Protocol` {}

extension String {

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: a C call takes the terminated pointer; span gives the safe form.
    public func withUnsafeBufferPointer<R, E: Swift::Error>(
        _ body: (UnsafeBufferPointer<Char>) throws(E) -> R
    ) throws(E) -> R {
        try unsafe body(UnsafeBufferPointer(start: _base, count: count))
    }
}

extension String {

    #if os(Windows)

        public typealias Char = UInt16

        public typealias Codec = Unicode.UTF16
    #else

        public typealias Char = UInt8

        public typealias Codec = Unicode.UTF8
    #endif

    public typealias CodeUnit = Char

    @inlinable
    public static var terminator: Char { 0 }
}

extension String {

    @unsafe
    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: a C call returns a terminated pointer; counting it is the point.
    public static func count(of pointer: UnsafePointer<Char>) -> Cardinal {
        var current = unsafe pointer
        while unsafe current.pointee != terminator {
            unsafe current = current.successor()
        }
        return Cardinal(UInt(unsafe current - pointer))
    }

    @available(*, deprecated, renamed: "count(of:)")
    @unsafe
    @inlinable
    public static func length(of pointer: UnsafePointer<Char>) -> Int {
        Int(bitPattern: unsafe count(of: pointer))
    }
}
