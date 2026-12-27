public import String

extension String::String {

    @inlinable
    public init(_ string: Swift::String) {
        let units = string.nativeUnits
        let count = units.count
        let start = unsafe Self.terminated(count: count) { start in unsafe units.initialize(start) }
        unsafe self.init(owning: start, count: count)
    }
}
