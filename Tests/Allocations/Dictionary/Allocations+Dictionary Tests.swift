#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Buffer
    import Buffer_Linear
    import Buffer_Sharing
    import Dictionary
    import Hash_Table
    import Hash_Table_Indexed
    import Index
    import Memory
    import Storage
    import Testing

    extension Allocations {
        typealias Column = Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<Int, Int>>>.Linear>
        typealias Unique = __Dictionary<Column>
        typealias Shared = __Dictionary<Buffer<Column>.Shared>

        @Test
        func `Dictionary counted by hand`() {
            let sixteen = Index<__DictionaryEntry<Int, Int>>.Count(16)
            var unique = Unique(minimumCapacity: .init(clamping: sixteen))
            var shared = Shared(minimumCapacity: .init(clamping: sixteen))
            for key in 1...4 {
                unique.insert(key: key, value: key)
                shared.insert(key: key, value: key)
            }
            let entry = __DictionaryEntry(key: 1, value: 2)
            let same = __DictionaryEntry(key: 1, value: 3)

            // CEILING: the elements, the hash slots' two planes and the rank plane, each held by the result.
            Self.record(
                "__Dictionary.init(minimumCapacity: Tagged<__DictionaryEntry<K, V>, Cardinal>) where K: Hashable, S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>",
                expected: 4
            ) {
                Benchmark.consume(Unique(minimumCapacity: .init(clamping: sixteen)).count)
            }
            // CEILING: the four of the column, and the box that shares it.
            Self.record(
                "__Dictionary.init(minimumCapacity: Tagged<__DictionaryEntry<K, V>, Cardinal>) where K: Hashable, S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared",
                expected: 5
            ) {
                Benchmark.consume(Shared(minimumCapacity: .init(clamping: sixteen)).count)
            }
            Self.record(
                "__Dictionary.insert(key: K, value: V) where K: Hashable, S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>",
                expected: 0
            ) {
                Benchmark.consume(unique.insert(key: 5, value: 5))
            }
            Self.record(
                "__Dictionary.insert(key: K, value: V) where K: Hashable, S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared",
                expected: 0
            ) {
                Benchmark.consume(shared.insert(key: 5, value: 5))
            }
            Self.record(
                "__Dictionary.contains(key: K) where K: Hashable, S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>",
                expected: 0
            ) {
                Benchmark.consume(unique.contains(key: 3))
            }
            Self.record(
                "__Dictionary.contains(key: K) where K: Hashable, S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared",
                expected: 0
            ) {
                Benchmark.consume(shared.contains(key: 3))
            }
            Self.record(
                "__Dictionary.peek(forKey: K, _: (borrowing V) -> R) where K: Hashable, S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>",
                expected: 0
            ) {
                Benchmark.consume(unique.peek(forKey: 2) { $0 + 1 })
            }
            Self.record(
                "__Dictionary.peek(forKey: K, _: (borrowing V) -> R) where K: Hashable, S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared",
                expected: 0
            ) {
                Benchmark.consume(shared.peek(forKey: 2) { $0 + 1 })
            }
            Self.record(
                "__Dictionary.modify(forKey: K, _: (inout V) -> R) where K: Hashable, S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>",
                expected: 0
            ) {
                Benchmark.consume(unique.modify(forKey: 2) { $0 += 1 })
            }
            Self.record(
                "__Dictionary.modify(forKey: K, _: (inout V) -> R) where K: Hashable, S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared",
                expected: 0
            ) {
                Benchmark.consume(shared.modify(forKey: 2) { $0 += 1 })
            }
            Self.record(
                "__Dictionary.remove(forKey: K) where K: Hashable, S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>",
                expected: 0
            ) {
                Benchmark.consume(unique.remove(forKey: 4))
                unique.insert(key: 4, value: 4)
            }
            Self.record(
                "__Dictionary.remove(forKey: K) where K: Hashable, S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared",
                expected: 0
            ) {
                Benchmark.consume(shared.remove(forKey: 4))
                shared.insert(key: 4, value: 4)
            }
            Self.record(
                "__Dictionary.removeAll(capacity: Buffer.Retention) where K: Hashable, S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>",
                expected: 0
            ) {
                unique.removeAll(capacity: .kept)
                unique.insert(key: 1, value: 1)
            }
            Self.record(
                "__Dictionary.removeAll(capacity: Buffer.Retention) where K: Hashable, S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared",
                expected: 0
            ) {
                shared.removeAll(capacity: .kept)
                shared.insert(key: 1, value: 1)
            }
            Self.record(
                "__Dictionary.forEach(_: (borrowing K, borrowing V) -> Void) where K: Hashable, S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>",
                expected: 0
            ) {
                var sum = 0
                unique.forEach { key, value in sum += key + value }
                Benchmark.consume(sum)
            }
            Self.record(
                "__Dictionary.forEach(_: (borrowing K, borrowing V) -> Void) where K: Hashable, S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared",
                expected: 0
            ) {
                var sum = 0
                shared.forEach { key, value in sum += key + value }
                Benchmark.consume(sum)
            }
            Self.record("__Dictionary.count", expected: 0) { Benchmark.consume(unique.count) }
            Self.record("__Dictionary.isEmpty", expected: 0) { Benchmark.consume(shared.isEmpty) }
            Self.record("__Dictionary.capacity", expected: 0) { Benchmark.consume(unique.capacity) }
            Self.record(
                "__Dictionary.clone() where K: Hashable, S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>",
                expected: 2
            ) {
                Benchmark.consume(unique.clone().count)
            }
            Self.record(
                "__Dictionary.clone() where S: Copyable, S: Store.Protocol",
                expected: 3
            ) {
                Benchmark.consume(shared.clone().count)
            }
            Self.record("__Dictionary.take()", expected: 4) {
                Benchmark.consume(Unique(minimumCapacity: .init(clamping: sixteen)).take().count)
            }
            Self.record("__DictionaryEntry.==(_:_:)", expected: 0) { Benchmark.consume(entry == same) }
            Self.record("__DictionaryEntry.hash(into:)", expected: 0) {
                var hasher = Hasher()
                entry.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
            Self.record("__DictionaryEntry.take()", expected: 0) {
                Benchmark.consume(__DictionaryEntry(key: 1, value: 2).take())
            }
        }
    }
#endif
