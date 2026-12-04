public import Buffer
public import Buffer_Linear
public import Buffer_Shared
public import Cardinal
public import Dictionary
public import Hash_Indexed_Primitive
public import Hash_Table_Primitive
import Index
public import Memory
public import Memory_Allocator
public import Memory_Allocator_Protocol
public import Storage
public import Store
public import Tagged

@_documentation(visibility: public)
@frozen
public struct __DictionaryOrdered<S: ~Copyable>: ~Copyable {

    @usableFromInline
    package var store: S

    @inlinable
    public init(store: consuming S) {
        self.store = store
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    public consuming func take() -> S {
        store
    }
}

extension __DictionaryOrdered: Copyable where S: Copyable {}

extension __DictionaryOrdered: Sendable where S: Sendable & ~Copyable {}

extension __DictionaryOrdered where S: Store.`Protocol` & ~Copyable {

    /// The element the dictionary stores: a key and its value.
    public typealias Entry = S.Element
}

extension __DictionaryOrdered
where
    S: ~Copyable,
    S: Store.`Protocol` & Buffer.`Protocol`
{

    public typealias Shared = __DictionaryOrdered<Buffer<S>.Shared>
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    public init<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        minimumCapacity: Tagged<__DictionaryEntry<K, V>, Cardinal> = .zero
    )
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        self.init(store: S(minimumCapacity: minimumCapacity))
    }

    @inlinable
    public init<K: Swift::Hashable, V>(
        minimumCapacity: Tagged<__DictionaryEntry<K, V>, Cardinal> = .zero
    )
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        self.init(
            store: .init(
                Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>(minimumCapacity: minimumCapacity)
            )
        )
    }

    @inlinable
    public init<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        minimumCapacity: Tagged<__DictionaryEntry<K, V>, Cardinal> = .zero
    )
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        self.init(
            store: .init(
                Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>(minimumCapacity: minimumCapacity)
            )
        )
    }
}

extension __DictionaryOrdered: Swift::Sequence
where S: Copyable & Store.`Protocol` & Buffer.`Protocol`, S.Element: Copyable {

    public typealias Element = S.Element

    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(base: self)
    }

    @inlinable
    public var underestimatedCount: Int {
        Int(bitPattern: store.count)
    }
}

extension __DictionaryOrdered where S: ~Copyable, S: Store.`Protocol` & Buffer.`Protocol` {

    @inlinable
    public var count: Tagged<S.Element, Cardinal> { store.count }

    @inlinable
    public var isEmpty: Bool { store.isEmpty }

    @inlinable
    public var capacity: Tagged<S.Element, Cardinal> { store.capacity }
}

extension __DictionaryOrdered where S: Copyable, S: Store.`Protocol` {

    @inlinable
    public borrowing func clone() -> Self {
        var result = copy self
        result.store.unshare()
        return result
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    @discardableResult
    public mutating func insert<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        key: consuming K,
        value: consuming V
    ) -> V?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        if let slot = store.position(
            matching: Hash.Value(_unchecked: key.hashValue),
            context: key,
            equals: { (candidate: borrowing __DictionaryEntry<K, V>, probe: borrowing K) in
                candidate.key == probe
            }
        ) {
            var displaced = consume value
            swap(&store[slot].value, &displaced)
            return displaced
        }
        _ = store.insert(__DictionaryEntry(key: key, value: value))
        return nil
    }

    @inlinable
    @discardableResult
    public mutating func insert<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        key: consuming K,
        value: consuming V
    ) -> V?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.withUnique(consuming: __DictionaryEntry(key: key, value: value)) { column, entry in
            if let slot = column.position(
                matching: Hash.Value(_unchecked: entry.hashValue),
                context: entry,
                equals: {
                    (candidate: borrowing __DictionaryEntry<K, V>, probe: borrowing __DictionaryEntry<K, V>) in
                    candidate == probe
                }
            ) {

                var displaced = consume entry
                swap(&column[slot].value, &displaced.value)
                return displaced.take()
            }
            _ = column.insert(entry)
            return nil
        }
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    public func contains<K: Swift::Hashable & ~Copyable, V: ~Copyable>(key: borrowing K) -> Bool
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        store.position(
            matching: Hash.Value(_unchecked: key.hashValue),
            context: key,
            equals: { (candidate: borrowing __DictionaryEntry<K, V>, probe: borrowing K) in
                candidate.key == probe
            }
        ) != nil
    }

    @inlinable
    public func contains<K: Swift::Hashable & ~Copyable, V: ~Copyable>(key: borrowing K) -> Bool
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.withColumn { column in
            column.position(
                matching: Hash.Value(_unchecked: key.hashValue),
                context: key,
                equals: { (candidate: borrowing __DictionaryEntry<K, V>, probe: borrowing K) in
                    candidate.key == probe
                }
            ) != nil
        }
    }

    @inlinable
    public func peek<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        forKey key: borrowing K,
        _ body: (borrowing V) -> R
    ) -> R?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        guard
            let slot = store.position(
                matching: Hash.Value(_unchecked: key.hashValue),
                context: key,
                equals: { (candidate: borrowing __DictionaryEntry<K, V>, probe: borrowing K) in
                    candidate.key == probe
                }
            )
        else {
            return nil
        }
        return body(store[slot].value)
    }

    @available(*, deprecated, renamed: "peek(forKey:_:)")
    @inlinable
    public func withValue<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        forKey key: borrowing K,
        _ body: (borrowing V) -> R
    ) -> R?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        peek(forKey: key, body)
    }

    @inlinable
    public func peek<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        forKey key: borrowing K,
        _ body: (borrowing V) -> R
    ) -> R?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.withColumn { column -> R? in
            guard
                let slot = column.position(
                    matching: Hash.Value(_unchecked: key.hashValue),
                    context: key,
                    equals: { (candidate: borrowing __DictionaryEntry<K, V>, probe: borrowing K) in
                        candidate.key == probe
                    }
                )
            else {
                return nil
            }
            return body(column[slot].value)
        }
    }

    @available(*, deprecated, renamed: "peek(forKey:_:)")
    @inlinable
    public func withValue<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        forKey key: borrowing K,
        _ body: (borrowing V) -> R
    ) -> R?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        peek(forKey: key, body)
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    public mutating func modify<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        forKey key: borrowing K,
        _ body: (inout V) -> R
    ) -> R?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        guard
            let slot = store.position(
                matching: Hash.Value(_unchecked: key.hashValue),
                context: key,
                equals: { (candidate: borrowing __DictionaryEntry<K, V>, probe: borrowing K) in
                    candidate.key == probe
                }
            )
        else {
            return nil
        }
        return body(&store[slot].value)
    }

    @available(*, deprecated, renamed: "modify(forKey:_:)")
    @inlinable
    public mutating func withMutableValue<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        forKey key: borrowing K,
        _ body: (inout V) -> R
    ) -> R?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        modify(forKey: key, body)
    }

    @inlinable
    public mutating func modify<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        forKey key: borrowing K,
        _ body: (inout V) -> R
    ) -> R?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.withUnique { column -> R? in
            guard
                let slot = column.position(
                    matching: Hash.Value(_unchecked: key.hashValue),
                    context: key,
                    equals: { (candidate: borrowing __DictionaryEntry<K, V>, probe: borrowing K) in
                        candidate.key == probe
                    }
                )
            else {
                return nil
            }
            return body(&column[slot].value)
        }
    }

    @available(*, deprecated, renamed: "modify(forKey:_:)")
    @inlinable
    public mutating func withMutableValue<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        forKey key: borrowing K,
        _ body: (inout V) -> R
    ) -> R?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        modify(forKey: key, body)
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    public mutating func remove<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        forKey key: borrowing K
    ) -> V?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        guard
            let entry = store.remove(
                matching: Hash.Value(_unchecked: key.hashValue),
                context: key,
                equals: { (candidate: borrowing __DictionaryEntry<K, V>, probe: borrowing K) in
                    candidate.key == probe
                }
            )
        else {
            return nil
        }
        return entry.take()
    }

    @available(*, deprecated, renamed: "remove(forKey:)")
    @inlinable
    public mutating func removeValue<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        forKey key: borrowing K
    ) -> V?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        remove(forKey: key)
    }

    @inlinable
    public mutating func remove<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        forKey key: borrowing K
    ) -> V?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.withUnique { column -> V? in
            guard
                let entry = column.remove(
                    matching: Hash.Value(_unchecked: key.hashValue),
                    context: key,
                    equals: { (candidate: borrowing __DictionaryEntry<K, V>, probe: borrowing K) in
                        candidate.key == probe
                    }
                )
            else {
                return nil
            }
            return entry.take()
        }
    }

    @available(*, deprecated, renamed: "remove(forKey:)")
    @inlinable
    public mutating func removeValue<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        forKey key: borrowing K
    ) -> V?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        remove(forKey: key)
    }

    @inlinable
    public mutating func removeAll<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        capacity: Retention = .kept
    )
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        store.removeAll(keepingCapacity: capacity == .kept)
    }

    @available(*, deprecated, message: "rewrite: removeAll(capacity: $0 ? .kept : .released)")
    @inlinable
    public mutating func removeAll<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        keepingCapacity: Bool
    )
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        removeAll(capacity: keepingCapacity ? .kept : .released)
    }

    @inlinable
    public mutating func removeAll<K: Swift::Hashable, V>(capacity: Retention = .kept)
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        let minimum: Tagged<__DictionaryEntry<K, V>, Cardinal> =
            capacity == .kept ? store.capacity : .zero
        self.store = .init(
            Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>(minimumCapacity: minimum)
        )
    }

    @available(*, deprecated, message: "rewrite: removeAll(capacity: $0 ? .kept : .released)")
    @inlinable
    public mutating func removeAll<K: Swift::Hashable, V>(keepingCapacity: Bool)
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        removeAll(capacity: keepingCapacity ? .kept : .released)
    }

    @inlinable
    public mutating func removeAll<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        capacity: Retention = .kept
    )
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        let minimum: Tagged<__DictionaryEntry<K, V>, Cardinal> =
            capacity == .kept ? store.capacity : .zero
        self.store = .init(
            Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>(minimumCapacity: minimum)
        )
    }

    @available(*, deprecated, message: "rewrite: removeAll(capacity: $0 ? .kept : .released)")
    @inlinable
    public mutating func removeAll<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        keepingCapacity: Bool
    )
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        removeAll(capacity: keepingCapacity ? .kept : .released)
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    public func forEach<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        _ body: (borrowing K, borrowing V) -> Void
    )
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        store.forEach { entry in body(entry.key, entry.value) }
    }

    @inlinable
    public func forEach<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        _ body: (borrowing K, borrowing V) -> Void
    )
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.withColumn { column in
            column.forEach { entry in body(entry.key, entry.value) }
        }
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    public func clone<K: Swift::Hashable, V>() -> Self
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        Self(store: store.clone())
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    public subscript<K: Swift::Hashable, V>(key: K) -> V?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        get { peek(forKey: key) { $0 } }
        set {
            if let newValue {
                insert(key: key, value: newValue)
            } else {
                _ = remove(forKey: key)
            }
        }
    }

    @inlinable
    public mutating func set<K: Swift::Hashable, V>(_ key: K, _ value: V)
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        insert(key: key, value: value)
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    public func index<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        forKey key: borrowing K
    ) -> Index::Index<__DictionaryEntry<K, V>>?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        store.position(
            matching: Hash.Value(_unchecked: key.hashValue),
            context: key,
            equals: { (candidate: borrowing __DictionaryEntry<K, V>, probe: borrowing K) in
                candidate.key == probe
            }
        )
    }

    @inlinable
    public func index<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        forKey key: borrowing K
    ) -> Index::Index<__DictionaryEntry<K, V>>?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.withColumn { column in
            column.position(
                matching: Hash.Value(_unchecked: key.hashValue),
                context: key,
                equals: { (candidate: borrowing __DictionaryEntry<K, V>, probe: borrowing K) in
                    candidate.key == probe
                }
            )
        }
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    public func key<K: Swift::Hashable, V: ~Copyable>(
        at position: Index::Index<__DictionaryEntry<K, V>>
    ) -> K
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        precondition(
            position < store.count.map(Ordinal.init),
            "ordered index domain: position out of bounds"
        )
        return store[position].key
    }

    @inlinable
    public func key<K: Swift::Hashable, V: ~Copyable>(
        at position: Index::Index<__DictionaryEntry<K, V>>
    ) -> K
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.withColumn { column in
            precondition(
                position < column.count.map(Ordinal.init),
                "ordered index domain: position out of bounds"
            )
            return column[position].key
        }
    }

    @inlinable
    public func value<K: Swift::Hashable & ~Copyable, V>(
        at position: Index::Index<__DictionaryEntry<K, V>>
    ) -> V
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        precondition(
            position < store.count.map(Ordinal.init),
            "ordered index domain: position out of bounds"
        )
        return store[position].value
    }

    @inlinable
    public func value<K: Swift::Hashable & ~Copyable, V>(
        at position: Index::Index<__DictionaryEntry<K, V>>
    ) -> V
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.withColumn { column in
            precondition(
                position < column.count.map(Ordinal.init),
                "ordered index domain: position out of bounds"
            )
            return column[position].value
        }
    }

    @inlinable
    public func entry<K: Swift::Hashable, V>(
        at position: Index::Index<__DictionaryEntry<K, V>>
    ) -> (key: K, value: V)
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        precondition(
            position < store.count.map(Ordinal.init),
            "ordered index domain: position out of bounds"
        )
        return (key: store[position].key, value: store[position].value)
    }

    @inlinable
    public func entry<K: Swift::Hashable, V>(
        at position: Index::Index<__DictionaryEntry<K, V>>
    ) -> (key: K, value: V)
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.withColumn { column in
            precondition(
                position < column.count.map(Ordinal.init),
                "ordered index domain: position out of bounds"
            )
            return (key: column[position].key, value: column[position].value)
        }
    }

    @inlinable
    public func peek<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        at position: Index::Index<__DictionaryEntry<K, V>>,
        _ body: (borrowing V) -> R
    ) -> R
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        precondition(
            position < store.count.map(Ordinal.init),
            "ordered index domain: position out of bounds"
        )
        return body(store[position].value)
    }

    @available(*, deprecated, renamed: "peek(at:_:)")
    @inlinable
    public func withValue<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        at position: Index::Index<__DictionaryEntry<K, V>>,
        _ body: (borrowing V) -> R
    ) -> R
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        peek(at: position, body)
    }

    @inlinable
    public func peek<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        at position: Index::Index<__DictionaryEntry<K, V>>,
        _ body: (borrowing V) -> R
    ) -> R
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.withColumn { column in
            precondition(
                position < column.count.map(Ordinal.init),
                "ordered index domain: position out of bounds"
            )
            return body(column[position].value)
        }
    }

    @available(*, deprecated, renamed: "peek(at:_:)")
    @inlinable
    public func withValue<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        at position: Index::Index<__DictionaryEntry<K, V>>,
        _ body: (borrowing V) -> R
    ) -> R
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        peek(at: position, body)
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    public mutating func modify<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        at position: Index::Index<__DictionaryEntry<K, V>>,
        _ body: (inout V) -> R
    ) -> R
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        precondition(
            position < store.count.map(Ordinal.init),
            "ordered index domain: position out of bounds"
        )
        return body(&store[position].value)
    }

    @available(*, deprecated, renamed: "modify(at:_:)")
    @inlinable
    public mutating func withMutableValue<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        at position: Index::Index<__DictionaryEntry<K, V>>,
        _ body: (inout V) -> R
    ) -> R
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        modify(at: position, body)
    }

    @inlinable
    public mutating func modify<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        at position: Index::Index<__DictionaryEntry<K, V>>,
        _ body: (inout V) -> R
    ) -> R
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.withUnique { column in
            precondition(
                position < column.count.map(Ordinal.init),
                "ordered index domain: position out of bounds"
            )
            return body(&column[position].value)
        }
    }

    @available(*, deprecated, renamed: "modify(at:_:)")
    @inlinable
    public mutating func withMutableValue<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        at position: Index::Index<__DictionaryEntry<K, V>>,
        _ body: (inout V) -> R
    ) -> R
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        modify(at: position, body)
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    public mutating func removeAll<K: Swift::Hashable, V>(
        where shouldBeRemoved: (borrowing K, borrowing V) -> Bool
    )
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        var kept = Self()
        var removed = false
        forEach { key, value in
            if shouldBeRemoved(key, value) {
                removed = true
            } else {
                kept.insert(key: copy key, value: copy value)
            }
        }
        if removed { self = kept }
    }

    @inlinable
    @discardableResult
    public mutating func insert<K: Swift::Hashable, V>(
        key: K,
        value: V,
        at position: Index::Index<__DictionaryEntry<K, V>>
    ) -> V?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        if contains(key: key) {
            return insert(key: key, value: value)
        }
        var rearranged = Self()
        var current: Index::Index<__DictionaryEntry<K, V>> = .zero
        var placed = false
        forEach { existing, existingValue in
            if current == position {
                rearranged.insert(key: key, value: value)
                placed = true
            }
            rearranged.insert(key: copy existing, value: copy existingValue)
            current += .one
        }
        if !placed {
            rearranged.insert(key: key, value: value)
        }
        self = rearranged
        return nil
    }

    @available(*, deprecated, message: "rewrite: insert(key: $0, value: $1, at: Index(Ordinal(UInt($2))))")
    @inlinable
    @discardableResult
    public mutating func insert<K: Swift::Hashable, V>(
        key: K,
        value: V,
        atRank rank: Int
    ) -> V?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        let end: Index::Index<__DictionaryEntry<K, V>> = count.map(Ordinal.init)
        return insert(key: key, value: value, at: rank < 0 ? end : Index::Index(Ordinal(UInt(rank))))
    }
}
