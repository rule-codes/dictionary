#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Dictionary_Persistent
    import Testing

    extension Allocations {

        @Test
        func `Dictionary Persistent counted by hand`() {
            var dictionary = __DictionaryPersistent<Int, Int>()
            for key in 0..<100 { dictionary.insert(key: key, value: key) }
            Self.record("__DictionaryPersistent.contains(key:)", expected: 0) {
                Benchmark.consume(dictionary.contains(key: 50))
            }
            Self.record("__DictionaryPersistent.count", expected: 0) { Benchmark.consume(dictionary.count) }
            Self.record("__DictionaryPersistent.isEmpty", expected: 0) { Benchmark.consume(dictionary.isEmpty) }
            Self.record("__DictionaryPersistent.insert(key:value:)", expected: 0) {
                Benchmark.consume(dictionary.insert(key: 50, value: 1))
            }
            Self.record("__DictionaryPersistent.modify(forKey:_:)", expected: 0) {
                Benchmark.consume(dictionary.modify(forKey: 50) { $0 += 1 } != nil)
            }
        }

        @Test
        func `Dictionary Persistent members counted by hand`() {
            var dictionary = __DictionaryPersistent<Int, Int>()
            var other = __DictionaryPersistent<Int, Int>()
            dictionary.insert(key: 1, value: 1)
            other.insert(key: 1, value: 1)
            Self.record("__DictionaryPersistent.subscript(_:)", expected: 0) {
                Benchmark.consume(dictionary[1])
            }
            Self.record("__DictionaryPersistent.remove(forKey:)", expected: 0) {
                Benchmark.consume(dictionary.remove(forKey: 9))
            }
            Self.record("__DictionaryPersistent.removeAll()", expected: 0) {
                var emptied = dictionary
                emptied.removeAll()
                Benchmark.consume(emptied.count)
            }
            Self.record("__DictionaryPersistent.==(_:_:)", expected: 0) {
                Benchmark.consume(dictionary == other)
            }
            Self.record("__DictionaryPersistent.hash(into:)", expected: 0) {
                var hasher = Hasher()
                dictionary.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
            Self.record("__DictionaryPersistent.underestimatedCount", expected: 0) {
                Benchmark.consume(dictionary.underestimatedCount)
            }
            Self.record("__DictionaryPersistent.makeIterator()", expected: 0) {
                Benchmark.consume(dictionary.makeIterator())
            }
            Self.record("__DictionaryPersistent.Iterator.next()", expected: 0) {
                var iterator = dictionary.makeIterator()
                Benchmark.consume(iterator.next())
            }
            Self.record("__DictionaryPersistent.merging(_:resolving:)", expected: 3) {
                Benchmark.consume(dictionary.merging(other) { _, first, _ in first })
            }
        }
    }
#endif
