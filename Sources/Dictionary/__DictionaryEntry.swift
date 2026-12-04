public import Hash_Table_Primitive

/// A key and its value: the element a dictionary stores, spelled `Dictionary<K, V>.Entry`.
@_documentation(visibility: public)
@frozen
public struct __DictionaryEntry<Key: Swift::Hashable & ~Copyable, Value: ~Copyable>: ~Copyable {

    public let key: Key

    public var value: Value

    @inlinable
    public init(key: consuming Key, value: consuming Value) {
        self.key = key
        self.value = value
    }
}

extension __DictionaryEntry: Copyable where Key: Copyable, Value: Copyable {}

extension __DictionaryEntry: Sendable where Key: Sendable & ~Copyable, Value: Sendable & ~Copyable {}

extension __DictionaryEntry: Swift::Hashable where Key: ~Copyable, Value: ~Copyable {

    @inlinable
    public borrowing func hash(into hasher: inout Hasher) {
        key.hash(into: &hasher)
    }

    @inlinable
    public static func == (lhs: borrowing Self, rhs: borrowing Self) -> Bool {
        lhs.key == rhs.key
    }
}

extension __DictionaryEntry where Key: ~Copyable, Value: ~Copyable {

    @inlinable
    public consuming func take() -> Value {
        value
    }
}

extension Hash {

    @available(*, deprecated, message: "rewrite: __DictionaryEntry<$0, $1>")
    public typealias Entry<Key: Swift::Hashable & ~Copyable, Value: ~Copyable> = __DictionaryEntry<Key, Value>
}
