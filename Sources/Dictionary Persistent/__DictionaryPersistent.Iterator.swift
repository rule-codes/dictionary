#if Persistent
    public import Hash_Trie

    extension __DictionaryPersistent {

        // UNFROZEN: its state is how iteration walks the trie, which may change.
        public struct Iterator {

            @usableFromInline
            var base: Hash.Trie<Key, Value>.Iterator

            @inlinable
            init(_ base: Hash.Trie<Key, Value>.Iterator) {
                self.base = base
            }
        }
    }

    extension __DictionaryPersistent.Iterator: Sendable where Key: Sendable, Value: Sendable {}

    extension __DictionaryPersistent.Iterator: Swift::IteratorProtocol {

        @inlinable
        public mutating func next() -> (key: Key, value: Value)? { base.next() }
    }

    extension __DictionaryPersistent: Swift::Sequence {

        @inlinable
        public var underestimatedCount: Int { trie.underestimatedCount }

        @inlinable
        public func makeIterator() -> Iterator { Iterator(trie.makeIterator()) }
    }
#endif
