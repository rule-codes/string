public import Memory
public import Span

@safe
@frozen public struct String: ~Copyable {

    @usableFromInline
    internal let _storage: Memory.Heap
}

extension String {

    @inlinable
    public var count: Int {
        let byteCount = Int(bitPattern: _storage.capacity)
        return byteCount / MemoryLayout<Char>.stride &- 1
    }
}

extension String {

    @unsafe
    @inlinable
    package static func terminated<E: Swift::Error>(
        count: Int,
        filling fill: (UnsafeMutablePointer<Char>) throws(E) -> Void
    ) throws(E) -> UnsafeMutablePointer<Char> {
        let start = UnsafeMutablePointer<Char>.allocate(capacity: count + 1)
        do throws(E) {
            try unsafe fill(start)
        } catch {
            unsafe start.deallocate()
            throw error
        }
        unsafe (start + count).initialize(to: Self.terminator)
        return unsafe start
    }

    @unsafe
    @inlinable
    package init(owning start: UnsafeMutablePointer<Char>, count: Int) {
        unsafe self._storage = Memory.Heap(
            adopting: UnsafeMutableRawBufferPointer(
                UnsafeMutableBufferPointer(start: start, count: count + 1)
            )
        )
    }
}

extension String {

    @inlinable
    @unsafe
    public init(adopting pointer: UnsafeMutablePointer<String.Char>, count: Cardinal) {
        let count = Int(bitPattern: count)
        precondition(
            unsafe (count >= 0 && pointer[count] == Self.terminator),
            "String: adopted buffer must be null-terminated"
        )
        unsafe self.init(owning: pointer, count: count)
    }

    @inlinable
    public init(copying view: borrowing String.Borrowed) {
        let count = view.count
        let source = unsafe view.pointer
        let start = unsafe Self.terminated(count: count) { start in
            for i in 0..<count {
                unsafe (start + i).initialize(to: source[i])
            }
        }
        unsafe self.init(owning: start, count: count)
    }

    @inlinable
    public init(_ span: Swift::Span<Char>) throws(Self.Error) {
        let start = try unsafe Self.terminated(count: span.count) { start throws(Self.Error) in
            for i in span.indices {
                let unit = span[i]
                guard unit != Self.terminator else { throw .terminator(index: i) }
                unsafe (start + i).initialize(to: unit)
            }
        }
        unsafe self.init(owning: start, count: span.count)
    }

    @inlinable
    public init(ascii literal: StaticString) throws(Self.Error) {
        let count = literal.withUTF8Buffer { $0.count }
        let start = try unsafe Self.terminated(count: count) { start throws(Self.Error) in
            let failure = literal.withUTF8Buffer { utf8 -> Self.Error? in
                for i in utf8.indices {
                    let byte = unsafe utf8[i]
                    guard (1..<0x80).contains(byte) else {
                        return byte == 0 ? .terminator(index: i) : .notASCII(byte: byte, index: i)
                    }
                    unsafe (start + i).initialize(to: Char(byte))
                }
                return nil
            }
            if let failure { throw failure }
        }
        unsafe self.init(owning: start, count: count)
    }
}

extension String {

    @unsafe
    @inlinable
    package var _base: UnsafePointer<Char> {

        unsafe UnsafePointer(UnsafeRawPointer(unchecked: _storage.base).assumingMemoryBound(to: Char.self))
    }

    @unsafe
    @inlinable
    package var _units: UnsafeBufferPointer<Char> {
        unsafe UnsafeBufferPointer(start: _base, count: count)
    }

    @unsafe
    @inlinable
    public borrowing func withUnsafePointer<R: ~Copyable, E: Swift::Error>(
        _ body: (UnsafePointer<String.Char>) throws(E) -> R
    ) throws(E) -> R {
        try unsafe body(_base)
    }

    @unsafe
    @inlinable
    public var unsafeBaseAddress: UnsafePointer<String.Char> {
        unsafe _base
    }

    @inlinable
    public var view: String.Borrowed {
        @_lifetime(borrow self) borrowing get {
            let view = unsafe Self.Borrowed(_base, count: Cardinal(UInt(bitPattern: count)))
            return unsafe _overrideLifetime(view, borrowing: self)
        }
    }

    @inlinable
    public var span: Swift::Span<String.Char> {
        @_lifetime(borrow self) borrowing get {
            let s = unsafe Swift::Span(_unsafeElements: _units)
            return unsafe _overrideLifetime(s, borrowing: self)
        }
    }
}

extension String {

    @unsafe
    @inlinable
    public consuming func take() -> (pointer: UnsafeMutablePointer<String.Char>, count: Int) {

        let count = self.count
        return unsafe (_storage.take().base.assumingMemoryBound(to: Char.self), count)
    }
}

extension String: Span.`Protocol` {}

extension String {

    @inlinable
    @unsafe
    public func withUnsafeBufferPointer<R, E: Swift::Error>(
        _ body: (UnsafeBufferPointer<Char>) throws(E) -> R
    ) throws(E) -> R {
        try unsafe body(_units)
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
    public static func count(of pointer: UnsafePointer<Char>) -> Cardinal {
        var current = unsafe pointer
        while unsafe current.pointee != terminator {
            unsafe current = current.successor()
        }
        return Cardinal(UInt(bitPattern: unsafe current - pointer))
    }
}
