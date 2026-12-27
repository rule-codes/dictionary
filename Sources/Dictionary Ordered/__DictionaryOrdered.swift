public import Buffer
public import Buffer_Linear
public import Buffer_Sharing
public import Cardinal
public import Dictionary
public import Hash_Table
public import Hash_Table_Indexed
import Index
public import Memory
public import Span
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
where S: Copyable & Store.`Protocol` & Buffer.`Protocol` & Span.`Protocol`, S.Element: Copyable {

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
            Swift::swap(&store[slot].value, &displaced)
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
        store.modify(consuming: __DictionaryEntry(key: key, value: value)) { column, entry in
            if let slot = column.position(
                matching: Hash.Value(_unchecked: entry.hashValue),
                context: entry,
                equals: {
                    (candidate: borrowing __DictionaryEntry<K, V>, probe: borrowing __DictionaryEntry<K, V>) in
                    candidate == probe
                }
            ) {

                var displaced = consume entry
                Swift::swap(&column[slot].value, &displaced.value)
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
        store.read { column in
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

    @inlinable
    public func peek<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        forKey key: borrowing K,
        _ body: (borrowing V) -> R
    ) -> R?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.read { column -> R? in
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

    @inlinable
    public mutating func modify<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        forKey key: borrowing K,
        _ body: (inout V) -> R
    ) -> R?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.modify { column -> R? in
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

    @inlinable
    public mutating func remove<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        forKey key: borrowing K
    ) -> V?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.modify { column -> V? in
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

    @inlinable
    public mutating func removeAll<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        capacity: Buffer.Retention = .kept
    )
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        store.removeAll(capacity: capacity)
    }

    @inlinable
    public mutating func removeAll<K: Swift::Hashable, V>(capacity: Buffer.Retention = .kept)
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        if store.isUnique {
            store.modify { column in column.removeAll(capacity: capacity) }
            return
        }
        let minimum: Tagged<__DictionaryEntry<K, V>, Cardinal> =
            capacity == .kept ? store.capacity : .zero
        self.store = .init(
            Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>(minimumCapacity: minimum)
        )
    }

    @inlinable
    public mutating func removeAll<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        capacity: Buffer.Retention = .kept
    )
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        let minimum: Tagged<__DictionaryEntry<K, V>, Cardinal> =
            capacity == .kept ? store.capacity : .zero
        self.store = .init(
            Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>(minimumCapacity: minimum)
        )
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
        store.read { column in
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
        store.read { column in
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
    ) -> K?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        guard position < store.count.map(Ordinal.init) else { return nil }
        return store[position].key
    }

    @inlinable
    public func key<K: Swift::Hashable, V: ~Copyable>(
        at position: Index::Index<__DictionaryEntry<K, V>>
    ) -> K?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.read { column -> K? in
            guard position < column.count.map(Ordinal.init) else { return nil }
            return column[position].key
        }
    }

    @inlinable
    public func value<K: Swift::Hashable & ~Copyable, V>(
        at position: Index::Index<__DictionaryEntry<K, V>>
    ) -> V?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        guard position < store.count.map(Ordinal.init) else { return nil }
        return store[position].value
    }

    @inlinable
    public func value<K: Swift::Hashable & ~Copyable, V>(
        at position: Index::Index<__DictionaryEntry<K, V>>
    ) -> V?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.read { column -> V? in
            guard position < column.count.map(Ordinal.init) else { return nil }
            return column[position].value
        }
    }

    @inlinable
    public func entry<K: Swift::Hashable, V>(
        at position: Index::Index<__DictionaryEntry<K, V>>
    ) -> (key: K, value: V)?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        guard position < store.count.map(Ordinal.init) else { return nil }
        return (key: store[position].key, value: store[position].value)
    }

    @inlinable
    public func entry<K: Swift::Hashable, V>(
        at position: Index::Index<__DictionaryEntry<K, V>>
    ) -> (key: K, value: V)?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.read { column -> (key: K, value: V)? in
            guard position < column.count.map(Ordinal.init) else { return nil }
            return (key: column[position].key, value: column[position].value)
        }
    }

    @inlinable
    public func peek<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        at position: Index::Index<__DictionaryEntry<K, V>>,
        _ body: (borrowing V) -> R
    ) -> R?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        guard position < store.count.map(Ordinal.init) else { return nil }
        return body(store[position].value)
    }

    @inlinable
    public func peek<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        at position: Index::Index<__DictionaryEntry<K, V>>,
        _ body: (borrowing V) -> R
    ) -> R?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.read { column -> R? in
            guard position < column.count.map(Ordinal.init) else { return nil }
            return body(column[position].value)
        }
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    public mutating func modify<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        at position: Index::Index<__DictionaryEntry<K, V>>,
        _ body: (inout V) -> R
    ) -> R?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        guard position < store.count.map(Ordinal.init) else { return nil }
        return body(&store[position].value)
    }

    @inlinable
    public mutating func modify<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        at position: Index::Index<__DictionaryEntry<K, V>>,
        _ body: (inout V) -> R
    ) -> R?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        guard position < store.count.map(Ordinal.init) else { return nil }
        return store.modify { column in body(&column[position].value) }
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    @discardableResult
    public mutating func insert<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        key: consuming K,
        value: consuming V,
        at position: Index::Index<__DictionaryEntry<K, V>>
    ) -> V?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        let end = store.count.map(Ordinal.init)
        let displaced = insert(key: key, value: value)
        if position < end, end < store.count.map(Ordinal.init) { move(at: end, to: position) }
        return displaced
    }

    @inlinable
    @discardableResult
    public mutating func insert<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        key: consuming K,
        value: consuming V,
        at position: Index::Index<__DictionaryEntry<K, V>>
    ) -> V?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        let end = store.count.map(Ordinal.init)
        let displaced = insert(key: key, value: value)
        if position < end, end < store.count.map(Ordinal.init) { move(at: end, to: position) }
        return displaced
    }

    @inlinable
    @discardableResult
    public mutating func replace<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        at position: Index::Index<__DictionaryEntry<K, V>>,
        with replacement: consuming __DictionaryEntry<K, V>
    ) -> __DictionaryEntry<K, V>?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        guard position < store.count.map(Ordinal.init), store[position] == replacement else { return nil }
        return store.replace(at: position, with: replacement)
    }

    @inlinable
    @discardableResult
    public mutating func replace<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        at position: Index::Index<__DictionaryEntry<K, V>>,
        with replacement: consuming __DictionaryEntry<K, V>
    ) -> __DictionaryEntry<K, V>?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        guard position < store.count.map(Ordinal.init) else { return nil }
        return store.modify(consuming: replacement) { column, replacement -> __DictionaryEntry<K, V>? in
            guard column[position] == replacement else { return nil }
            return column.replace(at: position, with: replacement)
        }
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    @discardableResult
    public mutating func remove<K: Swift::Hashable & ~Copyable, V: ~Copyable>(at position: Index::Index<__DictionaryEntry<K, V>>) -> __DictionaryEntry<K, V>?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        guard position < store.count.map(Ordinal.init) else { return nil }
        return store.remove(at: position)
    }

    @inlinable
    @discardableResult
    public mutating func remove<K: Swift::Hashable & ~Copyable, V: ~Copyable>(at position: Index::Index<__DictionaryEntry<K, V>>) -> __DictionaryEntry<K, V>?
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        guard position < store.count.map(Ordinal.init) else { return nil }
        return store.modify { $0.remove(at: position) }
    }

    @inlinable
    @discardableResult
    public mutating func remove<K: Swift::Hashable & ~Copyable, V: ~Copyable>(in bounds: Swift::Range<Index::Index<__DictionaryEntry<K, V>>>) -> Bool
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        guard bounds.upperBound <= store.count.map(Ordinal.init) else { return false }
        store.remove(in: bounds)
        return true
    }

    @inlinable
    @discardableResult
    public mutating func remove<K: Swift::Hashable & ~Copyable, V: ~Copyable>(in bounds: Swift::Range<Index::Index<__DictionaryEntry<K, V>>>) -> Bool
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        guard bounds.upperBound <= store.count.map(Ordinal.init) else { return false }
        store.modify { $0.remove(in: bounds) }
        return true
    }

    @inlinable
    public mutating func removeAll<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        where shouldBeRemoved: (borrowing K, borrowing V) -> Bool
    )
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        store.removeAll { shouldBeRemoved($0.key, $0.value) }
    }

    @inlinable
    public mutating func removeAll<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        where shouldBeRemoved: (borrowing K, borrowing V) -> Bool
    )
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.modify { $0.removeAll { shouldBeRemoved($0.key, $0.value) } }
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    @discardableResult
    public mutating func swap<K: Swift::Hashable & ~Copyable, V: ~Copyable>(at i: Index::Index<__DictionaryEntry<K, V>>, with j: Index::Index<__DictionaryEntry<K, V>>) -> Bool
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        let end = store.count.map(Ordinal.init)
        guard i < end, j < end else { return false }
        store.swap(at: i, with: j)
        return true
    }

    @inlinable
    @discardableResult
    public mutating func swap<K: Swift::Hashable & ~Copyable, V: ~Copyable>(at i: Index::Index<__DictionaryEntry<K, V>>, with j: Index::Index<__DictionaryEntry<K, V>>) -> Bool
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        let end = store.count.map(Ordinal.init)
        guard i < end, j < end else { return false }
        store.modify { $0.swap(at: i, with: j) }
        return true
    }

    @inlinable
    @discardableResult
    public mutating func move<K: Swift::Hashable & ~Copyable, V: ~Copyable>(at source: Index::Index<__DictionaryEntry<K, V>>, to destination: Index::Index<__DictionaryEntry<K, V>>) -> Bool
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        let end = store.count.map(Ordinal.init)
        guard source < end, destination < end else { return false }
        store.move(at: source, to: destination)
        return true
    }

    @inlinable
    @discardableResult
    public mutating func move<K: Swift::Hashable & ~Copyable, V: ~Copyable>(at source: Index::Index<__DictionaryEntry<K, V>>, to destination: Index::Index<__DictionaryEntry<K, V>>) -> Bool
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        let end = store.count.map(Ordinal.init)
        guard source < end, destination < end else { return false }
        store.modify { $0.move(at: source, to: destination) }
        return true
    }

    @inlinable
    public mutating func reverse<K: Swift::Hashable & ~Copyable, V: ~Copyable>()
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        store.reverse()
    }

    @inlinable
    public mutating func reverse<K: Swift::Hashable & ~Copyable, V: ~Copyable>()
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.modify { $0.reverse() }
    }

    @inlinable
    public mutating func shuffle<K: Swift::Hashable & ~Copyable, V: ~Copyable>(using generator: inout some RandomNumberGenerator)
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        store.shuffle(using: &generator)
    }

    @inlinable
    public mutating func shuffle<K: Swift::Hashable & ~Copyable, V: ~Copyable>(using generator: inout some RandomNumberGenerator)
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.modify { $0.shuffle(using: &generator) }
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    public mutating func sort<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        by areInIncreasingOrder: (borrowing __DictionaryEntry<K, V>, borrowing __DictionaryEntry<K, V>) -> Bool
    )
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        store.sort(by: areInIncreasingOrder)
    }

    @inlinable
    public mutating func sort<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        by areInIncreasingOrder: (borrowing __DictionaryEntry<K, V>, borrowing __DictionaryEntry<K, V>) -> Bool
    )
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.modify { $0.sort(by: areInIncreasingOrder) }
    }

    @inlinable
    public mutating func partition<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        by belongsInSecondPartition: (borrowing K, borrowing V) -> Bool
    ) -> Index::Index<__DictionaryEntry<K, V>>
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear> {
        store.partition { belongsInSecondPartition($0.key, $0.value) }
    }

    @inlinable
    public mutating func partition<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        by belongsInSecondPartition: (borrowing K, borrowing V) -> Bool
    ) -> Index::Index<__DictionaryEntry<K, V>>
    where S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared {
        store.modify { $0.partition { belongsInSecondPartition($0.key, $0.value) } }
    }
}
