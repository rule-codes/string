public import Span
public import Tagged

extension Tagged where Underlying == String, Tag: ~Copyable & ~Escapable {

    public typealias CodeUnit = String.CodeUnit
}

extension Tagged where Underlying == String, Tag: ~Copyable & ~Escapable {

    @inlinable
    public static var terminator: String.Char { String.terminator }

    @unsafe
    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: a C call returns a terminated pointer; counting it is the point.
    public static func count(of pointer: UnsafePointer<String.Char>) -> Cardinal {
        unsafe String.count(of: pointer)
    }

    @available(*, deprecated, renamed: "count(of:)")
    @unsafe
    @inlinable
    public static func length(of pointer: UnsafePointer<String.Char>) -> Int {
        Int(bitPattern: unsafe String.count(of: pointer))
    }
}

extension Tagged where Underlying == String, Tag: ~Copyable & ~Escapable {

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: a C call hands over a terminated buffer it allocated; adopting it is the point.
    public init(adopting pointer: UnsafeMutablePointer<String.Char>, count: Cardinal) {
        unsafe self.init(_unchecked: String(adopting: pointer, count: count))
    }

    @_disfavoredOverload
    @available(*, deprecated, message: "rewrite: Tagged.init(adopting: $0, count: Cardinal(UInt($1)))")
    @inlinable
    public init(adopting pointer: UnsafeMutablePointer<String.Char>, count: Int) {
        unsafe self.init(adopting: pointer, count: Cardinal(UInt(count)))
    }

    @inlinable
    public init(copying view: borrowing String.Borrowed) {
        self.init(_unchecked: String(copying: view))
    }

    @inlinable
    public init(ascii literal: StaticString) {
        self.init(_unchecked: String(ascii: literal))
    }
}

extension Tagged where Underlying == String, Tag: ~Copyable & ~Escapable {

    @inlinable
    public var count: Int { underlying.count }

    @inlinable
    public var span: Swift::Span<String.Char> {
        @_lifetime(borrow self) borrowing get {
            let pointer = unsafe underlying.unsafeBaseAddress
            let count = underlying.count
            let span = unsafe Swift::Span(_unsafeStart: pointer, count: count)
            return unsafe _overrideLifetime(span, borrowing: self)
        }
    }

    @inlinable
    public var view: String.Borrowed {
        @_lifetime(borrow self) borrowing get {
            let pointer = unsafe underlying.unsafeBaseAddress
            let count = Cardinal(UInt(underlying.count))
            let borrowed = unsafe String.Borrowed(pointer, count: count)
            return unsafe _overrideLifetime(borrowed, borrowing: self)
        }
    }
}

extension Tagged where Underlying == String, Tag: ~Copyable & ~Escapable {

    @unsafe
    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: the buffer leaves as the terminated pointer a C call frees; giving it up is the point.
    public consuming func take() -> (pointer: UnsafeMutablePointer<String.Char>, count: Int) {
        unsafe Self.map(self) { (string: consuming String) in unsafe string.take() }.underlying
    }
}

// swift-format-ignore: AvoidRetroactiveConformances
extension Tagged: @retroactive Span.`Protocol`
where Underlying == String, Tag: ~Copyable & ~Escapable {}

extension Tagged where Underlying == String, Tag: ~Copyable & ~Escapable {

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: a C call takes the terminated pointer; span gives the safe form.
    public func withUnsafeBufferPointer<R, E: Swift::Error>(
        _ body: (UnsafeBufferPointer<String.Char>) throws(E) -> R
    ) throws(E) -> R {
        try unsafe underlying.withUnsafeBufferPointer(body)
    }
}
