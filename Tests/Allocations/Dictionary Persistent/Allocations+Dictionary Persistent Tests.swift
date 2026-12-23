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
    }
#endif
