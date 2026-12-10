public import String

extension String.Borrowed {

    @frozen
    public enum Laws {}
}

extension String.Borrowed.Laws {

    @inlinable
    public static func termination(_ view: borrowing String.Borrowed) -> Bool {
        unsafe view.pointer[view.count] == String.terminator
    }

    @inlinable
    public static func count(_ view: borrowing String.Borrowed) -> Bool {
        Int(bitPattern: unsafe String.count(of: view.pointer)) == view.count
    }

    @inlinable
    public static func span(_ view: borrowing String.Borrowed) -> Bool {
        view.span.count == view.count && view.length == view.count
    }
}
