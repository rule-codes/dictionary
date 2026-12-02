public import Buffer
public import Buffer_Linear_Primitive
public import Cardinal
public import Dictionary
public import Dictionary_Ordered_Core
public import Hash_Indexed_Primitive
public import Hash_Table_Primitive
import Index
public import Memory
public import Memory_Allocator
public import Memory_Allocator_Protocol
import Ordinal
public import Ownership_Shared_Primitive
public import Storage
public import Tagged

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    @discardableResult
    public mutating func insert<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        key: consuming K,
        value: consuming V
    ) -> V?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear> {
        if let slot = store.position(
            matching: Hash.Value(_unchecked: key.hashValue),
            context: key,
            equals: { (candidate: borrowing Hash.Entry<K, V>, probe: borrowing K) in
                candidate.key == probe
            }
        ) {
            var displaced = consume value
            swap(&store[slot].value, &displaced)
            return displaced
        }
        _ = store.insert(Hash.Entry(key: key, value: value))
        return nil
    }

    @inlinable
    @discardableResult
    public mutating func insert<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        key: consuming K,
        value: consuming V
    ) -> V?
    where S == Ownership.Shared<Hash.Entry<K, V>, Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear>> {
        store.withUnique(consuming: Hash.Entry(key: key, value: value)) { column, entry in
            if let slot = column.position(
                matching: Hash.Value(_unchecked: entry.hashValue),
                context: entry,
                equals: {
                    (candidate: borrowing Hash.Entry<K, V>, probe: borrowing Hash.Entry<K, V>) in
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
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear> {
        store.position(
            matching: Hash.Value(_unchecked: key.hashValue),
            context: key,
            equals: { (candidate: borrowing Hash.Entry<K, V>, probe: borrowing K) in
                candidate.key == probe
            }
        ) != nil
    }

    @inlinable
    public func contains<K: Swift::Hashable & ~Copyable, V: ~Copyable>(key: borrowing K) -> Bool
    where S == Ownership.Shared<Hash.Entry<K, V>, Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear>> {
        store.withColumn { column in
            column.position(
                matching: Hash.Value(_unchecked: key.hashValue),
                context: key,
                equals: { (candidate: borrowing Hash.Entry<K, V>, probe: borrowing K) in
                    candidate.key == probe
                }
            ) != nil
        }
    }

    @inlinable
    public func withValue<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        forKey key: borrowing K,
        _ body: (borrowing V) -> R
    ) -> R?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear> {
        guard
            let slot = store.position(
                matching: Hash.Value(_unchecked: key.hashValue),
                context: key,
                equals: { (candidate: borrowing Hash.Entry<K, V>, probe: borrowing K) in
                    candidate.key == probe
                }
            )
        else {
            return nil
        }
        return body(store[slot].value)
    }

    @inlinable
    public func withValue<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        forKey key: borrowing K,
        _ body: (borrowing V) -> R
    ) -> R?
    where S == Ownership.Shared<Hash.Entry<K, V>, Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear>> {
        store.withColumn { column -> R? in
            guard
                let slot = column.position(
                    matching: Hash.Value(_unchecked: key.hashValue),
                    context: key,
                    equals: { (candidate: borrowing Hash.Entry<K, V>, probe: borrowing K) in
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
    public mutating func withMutableValue<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        forKey key: borrowing K,
        _ body: (inout V) -> R
    ) -> R?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear> {
        guard
            let slot = store.position(
                matching: Hash.Value(_unchecked: key.hashValue),
                context: key,
                equals: { (candidate: borrowing Hash.Entry<K, V>, probe: borrowing K) in
                    candidate.key == probe
                }
            )
        else {
            return nil
        }
        return body(&store[slot].value)
    }

    @inlinable
    public mutating func withMutableValue<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        forKey key: borrowing K,
        _ body: (inout V) -> R
    ) -> R?
    where S == Ownership.Shared<Hash.Entry<K, V>, Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear>> {
        store.withUnique { column -> R? in
            guard
                let slot = column.position(
                    matching: Hash.Value(_unchecked: key.hashValue),
                    context: key,
                    equals: { (candidate: borrowing Hash.Entry<K, V>, probe: borrowing K) in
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
    public mutating func removeValue<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        forKey key: borrowing K
    ) -> V?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear> {
        guard
            let entry = store.remove(
                matching: Hash.Value(_unchecked: key.hashValue),
                context: key,
                equals: { (candidate: borrowing Hash.Entry<K, V>, probe: borrowing K) in
                    candidate.key == probe
                }
            )
        else {
            return nil
        }
        return entry.take()
    }

    @inlinable
    public mutating func removeValue<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        forKey key: borrowing K
    ) -> V?
    where S == Ownership.Shared<Hash.Entry<K, V>, Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear>> {
        store.withUnique { column -> V? in
            guard
                let entry = column.remove(
                    matching: Hash.Value(_unchecked: key.hashValue),
                    context: key,
                    equals: { (candidate: borrowing Hash.Entry<K, V>, probe: borrowing K) in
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
        keepingCapacity: Bool = true
    )
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear> {
        store.removeAll(keepingCapacity: keepingCapacity)
    }

    @inlinable
    public mutating func removeAll<K: Swift::Hashable, V>(keepingCapacity: Bool = true)
    where S == Ownership.Shared<Hash.Entry<K, V>, Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear>> {
        let capacity: Tagged<Hash.Entry<K, V>, Cardinal> =
            keepingCapacity ? store.capacity : .zero
        self.store = Ownership.Shared(
            Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear>(minimumCapacity: capacity)
        )
    }

    @inlinable
    public mutating func removeAll<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        keepingCapacity: Bool = true
    )
    where S == Ownership.Shared<Hash.Entry<K, V>, Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear>> {
        let capacity: Tagged<Hash.Entry<K, V>, Cardinal> =
            keepingCapacity ? store.capacity : .zero
        self.store = Ownership.Shared(
            Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear>(minimumCapacity: capacity)
        )
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    public func forEach<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        _ body: (borrowing K, borrowing V) -> Void
    )
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear> {
        store.forEach { entry in body(entry.key, entry.value) }
    }

    @inlinable
    public func forEach<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        _ body: (borrowing K, borrowing V) -> Void
    )
    where S == Ownership.Shared<Hash.Entry<K, V>, Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear>> {
        store.withColumn { column in
            column.forEach { entry in body(entry.key, entry.value) }
        }
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    public func clone<K: Swift::Hashable, V>() -> Self
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear> {
        Self(store: store.clone())
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    public subscript<K: Swift::Hashable, V>(key: K) -> V?
    where S == Ownership.Shared<Hash.Entry<K, V>, Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear>> {
        get { withValue(forKey: key) { $0 } }
        set {
            if let newValue {
                insert(key: key, value: newValue)
            } else {
                _ = removeValue(forKey: key)
            }
        }
    }

    @inlinable
    public mutating func set<K: Swift::Hashable, V>(_ key: K, _ value: V)
    where S == Ownership.Shared<Hash.Entry<K, V>, Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear>> {
        insert(key: key, value: value)
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    public func index<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        forKey key: borrowing K
    ) -> Index::Index<Hash.Entry<K, V>>?
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear> {
        store.position(
            matching: Hash.Value(_unchecked: key.hashValue),
            context: key,
            equals: { (candidate: borrowing Hash.Entry<K, V>, probe: borrowing K) in
                candidate.key == probe
            }
        )
    }

    @inlinable
    public func index<K: Swift::Hashable & ~Copyable, V: ~Copyable>(
        forKey key: borrowing K
    ) -> Index::Index<Hash.Entry<K, V>>?
    where S == Ownership.Shared<Hash.Entry<K, V>, Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear>> {
        store.withColumn { column in
            column.position(
                matching: Hash.Value(_unchecked: key.hashValue),
                context: key,
                equals: { (candidate: borrowing Hash.Entry<K, V>, probe: borrowing K) in
                    candidate.key == probe
                }
            )
        }
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    public func key<K: Swift::Hashable, V: ~Copyable>(
        at position: Index::Index<Hash.Entry<K, V>>
    ) -> K
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear> {
        precondition(
            position < store.count.map(Ordinal.init),
            "ordered index domain: position out of bounds"
        )
        return store[position].key
    }

    @inlinable
    public func key<K: Swift::Hashable, V: ~Copyable>(
        at position: Index::Index<Hash.Entry<K, V>>
    ) -> K
    where S == Ownership.Shared<Hash.Entry<K, V>, Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear>> {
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
        at position: Index::Index<Hash.Entry<K, V>>
    ) -> V
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear> {
        precondition(
            position < store.count.map(Ordinal.init),
            "ordered index domain: position out of bounds"
        )
        return store[position].value
    }

    @inlinable
    public func value<K: Swift::Hashable & ~Copyable, V>(
        at position: Index::Index<Hash.Entry<K, V>>
    ) -> V
    where S == Ownership.Shared<Hash.Entry<K, V>, Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear>> {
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
        at position: Index::Index<Hash.Entry<K, V>>
    ) -> (key: K, value: V)
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear> {
        precondition(
            position < store.count.map(Ordinal.init),
            "ordered index domain: position out of bounds"
        )
        return (key: store[position].key, value: store[position].value)
    }

    @inlinable
    public func entry<K: Swift::Hashable, V>(
        at position: Index::Index<Hash.Entry<K, V>>
    ) -> (key: K, value: V)
    where S == Ownership.Shared<Hash.Entry<K, V>, Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear>> {
        store.withColumn { column in
            precondition(
                position < column.count.map(Ordinal.init),
                "ordered index domain: position out of bounds"
            )
            return (key: column[position].key, value: column[position].value)
        }
    }

    @inlinable
    public func withValue<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        at position: Index::Index<Hash.Entry<K, V>>,
        _ body: (borrowing V) -> R
    ) -> R
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear> {
        precondition(
            position < store.count.map(Ordinal.init),
            "ordered index domain: position out of bounds"
        )
        return body(store[position].value)
    }

    @inlinable
    public func withValue<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        at position: Index::Index<Hash.Entry<K, V>>,
        _ body: (borrowing V) -> R
    ) -> R
    where S == Ownership.Shared<Hash.Entry<K, V>, Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear>> {
        store.withColumn { column in
            precondition(
                position < column.count.map(Ordinal.init),
                "ordered index domain: position out of bounds"
            )
            return body(column[position].value)
        }
    }
}

extension __DictionaryOrdered where S: ~Copyable {

    @inlinable
    public mutating func withMutableValue<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        at position: Index::Index<Hash.Entry<K, V>>,
        _ body: (inout V) -> R
    ) -> R
    where S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear> {
        precondition(
            position < store.count.map(Ordinal.init),
            "ordered index domain: position out of bounds"
        )
        return body(&store[position].value)
    }

    @inlinable
    public mutating func withMutableValue<K: Swift::Hashable & ~Copyable, V: ~Copyable, R>(
        at position: Index::Index<Hash.Entry<K, V>>,
        _ body: (inout V) -> R
    ) -> R
    where S == Ownership.Shared<Hash.Entry<K, V>, Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Hash.Entry<K, V>>>.Linear>> {
        store.withUnique { column in
            precondition(
                position < column.count.map(Ordinal.init),
                "ordered index domain: position out of bounds"
            )
            return body(&column[position].value)
        }
    }
}
