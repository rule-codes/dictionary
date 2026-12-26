#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Buffer
    import Buffer_Linear
    import Buffer_Sharing
    import Dictionary
    import Dictionary_Ordered
    import Hash_Table
    import Hash_Table_Indexed
    import Index
    import Memory
    import Ordinal
    import Storage
    import Testing

    private protocol Reading {
        func sum() -> Int
    }

    private struct Reader<V>: Reading {
        var dictionary: __DictionaryOrdered<Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<Int, V>>>.Linear>>.Shared>

        func sum() -> Int {
            var sum = 0
            for entry in dictionary { sum &+= entry.key }
            dictionary.forEach { key, _ in sum &+= key }
            return sum
        }
    }

    extension Allocations {
        typealias Column = Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<Int, Int>>>.Linear>
        typealias Unique = __DictionaryOrdered<Column>
        typealias Shared = __DictionaryOrdered<Buffer<Column>.Shared>

        @Test
        func `Dictionary Ordered counted by hand`() {
            let sixteen = Index<__DictionaryEntry<Int, Int>>.Count(16)
            let first = Index<__DictionaryEntry<Int, Int>>(Ordinal(0))
            let second = Index<__DictionaryEntry<Int, Int>>(Ordinal(1))
            var unique = Unique(minimumCapacity: sixteen)
            var shared = Shared(minimumCapacity: sixteen)
            for key in 1...4 {
                unique.insert(key: key, value: key)
                shared.insert(key: key, value: key)
            }

            // CEILING: the elements, the hash slots' two planes and the rank plane, each held by the result.
            Self.record(
                "__DictionaryOrdered.init(minimumCapacity: Tagged<__DictionaryEntry<K, V>, Cardinal>) where K: Hashable, S == Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>",
                expected: 4
            ) {
                Benchmark.consume(Unique(minimumCapacity: sixteen).count)
            }
            // CEILING: the four of the column, and the box that shares it.
            Self.record(
                "__DictionaryOrdered.init(minimumCapacity: Tagged<__DictionaryEntry<K, V>, Cardinal>) where K: Hashable, S == Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>>.Shared",
                expected: 5
            ) {
                Benchmark.consume(Shared(minimumCapacity: sixteen).count)
            }
            Self.record("__DictionaryOrdered.insert(key:value:)", expected: 0) {
                Benchmark.consume(unique.insert(key: 5, value: 5))
                Benchmark.consume(shared.insert(key: 5, value: 5))
            }
            Self.record("__DictionaryOrdered.insert(key:value:at:)", expected: 0) {
                Benchmark.consume(unique.insert(key: 1, value: 9, at: first))
                Benchmark.consume(shared.insert(key: 1, value: 9, at: first))
            }
            Self.record("__DictionaryOrdered.swap(at:with:)", expected: 0) {
                unique.swap(at: first, with: second)
                shared.swap(at: first, with: second)
            }
            Self.record("__DictionaryOrdered.move(at:to:)", expected: 0) {
                unique.move(at: first, to: second)
                shared.move(at: first, to: second)
            }
            Self.record("__DictionaryOrdered.reverse()", expected: 0) {
                unique.reverse()
                shared.reverse()
            }
            var generator = SystemRandomNumberGenerator()
            Self.record("__DictionaryOrdered.shuffle(using:)", expected: 0) {
                unique.shuffle(using: &generator)
                shared.shuffle(using: &generator)
            }
            Self.record("__DictionaryOrdered.partition(by:)", expected: 0) {
                Benchmark.consume(unique.partition { key, _ in key == 1 })
                Benchmark.consume(shared.partition { key, _ in key == 1 })
            }
            Self.record("__DictionaryOrdered.replace(at:with:)", expected: 0) {
                Benchmark.consume(unique.replace(at: first, with: __DictionaryEntry(key: unique.key(at: first), value: 3)))
                Benchmark.consume(shared.replace(at: first, with: __DictionaryEntry(key: shared.key(at: first), value: 3)))
            }
            Self.record("__DictionaryOrdered.remove(at:)", expected: 0) {
                let uniqueEntry = unique.remove(at: second)
                Benchmark.consume(unique.insert(key: uniqueEntry.key, value: 1))
                let sharedEntry = shared.remove(at: second)
                Benchmark.consume(shared.insert(key: sharedEntry.key, value: 1))
            }
            Self.record("__DictionaryOrdered.remove(in:)", expected: 0) {
                let uniqueKey = unique.key(at: first)
                unique.remove(in: first..<second)
                Benchmark.consume(unique.insert(key: uniqueKey, value: 1))
                let sharedKey = shared.key(at: first)
                shared.remove(in: first..<second)
                Benchmark.consume(shared.insert(key: sharedKey, value: 1))
            }
            Self.record("__DictionaryOrdered.sort(by:)", expected: 1) {
                unique.sort { $0.key < $1.key }
            }
            Self.record("__DictionaryOrdered.set(_:_:)", expected: 0) { shared.set(2, 7) }
            Self.record("__DictionaryOrdered.subscript(_:)", expected: 0) {
                Benchmark.consume(shared[3])
                shared[3] = 8
            }
            Self.record("__DictionaryOrdered.contains(key:)", expected: 0) {
                Benchmark.consume(unique.contains(key: 3))
                Benchmark.consume(shared.contains(key: 3))
            }
            Self.record("__DictionaryOrdered.index(forKey:)", expected: 0) {
                Benchmark.consume(unique.index(forKey: 3))
                Benchmark.consume(shared.index(forKey: 3))
            }
            Self.record("__DictionaryOrdered.key(at:)", expected: 0) {
                Benchmark.consume(unique.key(at: first))
                Benchmark.consume(shared.key(at: first))
            }
            Self.record("__DictionaryOrdered.value(at:)", expected: 0) {
                Benchmark.consume(unique.value(at: first))
                Benchmark.consume(shared.value(at: first))
            }
            Self.record("__DictionaryOrdered.entry(at:)", expected: 0) {
                Benchmark.consume(unique.entry(at: first))
                Benchmark.consume(shared.entry(at: first))
            }
            Self.record("__DictionaryOrdered.peek(at:_:)", expected: 0) {
                Benchmark.consume(unique.peek(at: first) { $0 + 1 })
                Benchmark.consume(shared.peek(at: first) { $0 + 1 })
            }
            Self.record("__DictionaryOrdered.modify(at:_:)", expected: 0) {
                Benchmark.consume(unique.modify(at: first) { $0 += 1 })
                Benchmark.consume(shared.modify(at: first) { $0 += 1 })
            }
            Self.record("__DictionaryOrdered.peek(forKey:_:)", expected: 0) {
                Benchmark.consume(unique.peek(forKey: 2) { $0 + 1 })
                Benchmark.consume(shared.peek(forKey: 2) { $0 + 1 })
            }
            Self.record("__DictionaryOrdered.modify(forKey:_:)", expected: 0) {
                Benchmark.consume(unique.modify(forKey: 2) { $0 += 1 })
                Benchmark.consume(shared.modify(forKey: 2) { $0 += 1 })
            }
            Self.record("__DictionaryOrdered.remove(forKey:)", expected: 0) {
                Benchmark.consume(unique.remove(forKey: 4))
                Benchmark.consume(shared.remove(forKey: 4))
                unique.insert(key: 4, value: 4)
                shared.insert(key: 4, value: 4)
            }
            Self.record("__DictionaryOrdered.removeAll(where:)", expected: 0) {
                unique.removeAll { key, _ in key > 100 }
                shared.removeAll { key, _ in key > 100 }
            }
            Self.record("__DictionaryOrdered.removeAll(capacity:)", expected: 0) {
                unique.removeAll(capacity: .kept)
                shared.removeAll(capacity: .kept)
                unique.insert(key: 1, value: 1)
                shared.insert(key: 1, value: 1)
            }
            Self.record("__DictionaryOrdered.forEach(_:)", expected: 0) {
                var sum = 0
                unique.forEach { key, value in sum += key + value }
                shared.forEach { key, value in sum += key + value }
                Benchmark.consume(sum)
            }
            Self.record("__DictionaryOrdered.makeIterator()", expected: 0) {
                Benchmark.consume(shared.makeIterator())
            }
            let reader: any Reading = Reader(dictionary: shared)
            Self.record("__DictionaryOrdered.Iterator.next()", expected: 0) {
                Benchmark.consume(reader.sum())
            }
            Self.record("__DictionaryOrdered.underestimatedCount", expected: 0) {
                Benchmark.consume(shared.underestimatedCount)
            }
            Self.record("__DictionaryOrdered.count", expected: 0) { Benchmark.consume(unique.count) }
            Self.record("__DictionaryOrdered.isEmpty", expected: 0) { Benchmark.consume(shared.isEmpty) }
            Self.record("__DictionaryOrdered.capacity", expected: 0) { Benchmark.consume(unique.capacity) }
            Self.record("__DictionaryOrdered.clone()", expected: 10) {
                Benchmark.consume(unique.clone().count)
                Benchmark.consume(shared.clone().count)
            }
            Self.record("__DictionaryOrdered.take()", expected: 4) {
                Benchmark.consume(Unique(minimumCapacity: sixteen).take().count)
            }
        }
    }
#endif
