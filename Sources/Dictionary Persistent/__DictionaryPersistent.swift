#if Persistent
    public import Cardinal
    public import Dictionary
    public import Hash_Trie
    public import Tagged

    @_documentation(visibility: public)
    @frozen
    public struct __DictionaryPersistent<Key: Swift::Hashable, Value> {

        @usableFromInline
        var trie: Hash.Trie<Key, Value>

        @inlinable
        init(_ trie: Hash.Trie<Key, Value>) {
            self.trie = trie
        }

        @inlinable
        public init() {
            self.init(.init())
        }
    }

    extension __DictionaryPersistent: Sendable where Key: Sendable, Value: Sendable {}

    extension __DictionaryPersistent: Equatable where Value: Equatable {

        @inlinable
        public static func == (lhs: Self, rhs: Self) -> Bool { lhs.trie == rhs.trie }
    }

    extension __DictionaryPersistent: Hashable where Value: Swift::Hashable {

        @inlinable
        public func hash(into hasher: inout Hasher) {
            hasher.combine(trie)
        }
    }

    extension __DictionaryPersistent {

        public typealias Entry = __DictionaryEntry<Key, Value>

        @inlinable
        public var count: Tagged<Entry, Cardinal> { trie.count.retag() }

        @inlinable
        public var isEmpty: Bool { trie.isEmpty }

        @inlinable
        public func contains(key: Key) -> Bool { trie.contains(key: key) }

        @inlinable
        public subscript(key: Key) -> Value? {
            get { trie[key] }
            set {
                if let newValue {
                    trie.insert(key: key, value: newValue)
                } else {
                    trie.remove(key: key)
                }
            }
        }
    }

    extension __DictionaryPersistent {

        @inlinable
        @discardableResult
        public mutating func insert(key: Key, value: Value) -> Value? {
            trie.insert(key: key, value: value)
        }

        @inlinable
        public mutating func modify<R>(forKey key: Key, _ body: (inout Value) -> R) -> R? {
            trie.modify(key: key, body)
        }

        @inlinable
        @discardableResult
        public mutating func remove(forKey key: Key) -> Value? {
            trie.remove(key: key)
        }

        @inlinable
        public mutating func removeAll() {
            self = Self()
        }
    }

    extension __DictionaryPersistent where Value: Equatable {

        @inlinable
        public func merging<E: Swift::Error>(
            _ other: Self,
            resolving rule: (Key, Value, Value) throws(E) -> Value
        ) throws(E) -> Self {
            Self(try trie.algebra.union(other.trie, resolving: rule))
        }
    }
#endif
