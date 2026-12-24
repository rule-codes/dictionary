#if Persistent
    import Buffer_Test_Support
    import Cardinal
    import Dictionary_Persistent
    import Ordinal
    import Tagged
    import Testing

    private typealias Persistent<Key: Hashable, Value> = Dictionary<Key, Value>.Persistent

    @Suite
    struct `__DictionaryPersistent Tests` {

        @Test
        func `insert and remove hand back the value that was held`() {
            var dictionary = Persistent<String, Int>()
            #expect(dictionary.insert(key: "a", value: 1) == nil)
            #expect(dictionary.insert(key: "a", value: 2) == 1)
            #expect(dictionary.count == 1)
            #expect(dictionary.remove(forKey: "b") == nil)
            #expect(dictionary.remove(forKey: "a") == 2)
            #expect(dictionary.isEmpty)
        }

        @Test
        func `the trie of a dictionary makes that dictionary again`() {
            var dictionary = Persistent<String, Int>()
            dictionary["a"] = 1
            #expect(Persistent<String, Int>(trie: dictionary.trie) == dictionary)
        }

        @Test
        func `a key set to nil is removed`() {
            var dictionary = Persistent<String, Int>()
            dictionary["a"] = 1
            dictionary["b"] = 2
            dictionary["a"] = nil
            #expect(!dictionary.contains(key: "a"))
            #expect(dictionary["b"] == 2)
        }

        @Test
        func `modify changes the value in its place`() {
            var dictionary = Persistent<Int, [Int]>()
            var value: [Int] = []
            value.reserveCapacity(1_000)
            dictionary.insert(key: 1, value: value)
            value = []
            let capacity = dictionary.modify(forKey: 1) { held in
                held.append(7)
                return held.capacity
            }
            #expect(capacity.map { $0 >= 1_000 } == true)
            #expect(dictionary[1] == [7])
            #expect(dictionary.modify(forKey: 2) { $0.append(7) } == nil)
            #expect(dictionary.count == 1)
        }

        @Test
        func `modify and removeAll leave a copy as it was`() {
            var dictionary = Persistent<Int, Int>()
            for id in 0..<100 { dictionary.insert(key: id, value: id) }
            let copy = dictionary
            #expect(dictionary.modify(forKey: 50) { $0 = 0 } != nil)
            #expect(copy[50] == 50)
            dictionary.removeAll()
            #expect(dictionary == .init())
            #expect(copy.count == 100)
        }

        @Test
        func `iteration gives each entry once`() {
            var dictionary = Persistent<Int, Int>()
            for id in 0..<100 { dictionary.insert(key: id, value: id * 2) }
            var seen: [Int] = []
            for (key, value) in dictionary {
                #expect(value == key * 2)
                seen.append(key)
            }
            #expect(seen.sorted() == Array(0..<100))
            #expect(dictionary.underestimatedCount == 100)
        }

        @Test
        func `dictionaries built in different orders are equal and hash equally`() {
            var up = Persistent<Int, Int>()
            var down = Persistent<Int, Int>()
            for id in 0..<100 { up.insert(key: id, value: id) }
            for id in (0..<100).reversed() { down.insert(key: id, value: id) }
            #expect(up == down)
            #expect(up.hashValue == down.hashValue)
            down.insert(key: 50, value: 0)
            #expect(up != down)
        }

        @Test
        func `merging asks its rule only where two values differ`() {
            var left = Persistent<String, Int>()
            left["same"] = 1
            left["changed"] = 2
            left["left"] = 3
            var right = left
            right["left"] = nil
            right["changed"] = 5
            right["right"] = 4
            var asked: [String] = []
            let merged = left.merging(right) { key, left, right in
                asked.append(key)
                return left + right
            }
            #expect(asked == ["changed"])
            #expect(merged["same"] == 1)
            #expect(merged["changed"] == 7)
            #expect(merged["left"] == 3)
            #expect(merged["right"] == 4)
            #expect(merged.count == 4)
        }

        @Test
        func `merging gives the error of its rule`() {
            struct Refusal: Swift.Error {}
            var left = Persistent<Int, Int>()
            left[1] = 1
            var right = left
            right[1] = 2
            #expect(throws: Refusal.self) {
                try left.merging(right) { _, _, _ throws(Refusal) in throw Refusal() }
            }
        }

        @Test
        func `merging and comparing two near copies visit only what changed`() {
            let comparisons = Comparisons()
            var dictionary = Persistent<Key, Int>()
            for id in 0..<10_000 { dictionary.insert(key: Key(id, comparisons: comparisons), value: id) }
            var copy = dictionary
            copy.insert(key: Key(5_000), value: 0)
            copy.insert(key: Key(10_000, comparisons: comparisons), value: 0)
            comparisons.count = 0
            let merged = dictionary.merging(copy) { _, left, right in left + right }
            #expect(merged.count == 10_001)
            #expect(copy != dictionary)
            #expect(comparisons.count < 200)
        }

        @Test(arguments: Model.seeds(default: [0xD1C_0001, 0xD1C_0002, 0xD1C_0003]))
        func `every copy holds its own entries after each step on another`(seed: UInt64) {
            var random = Model.Random(seed: seed)
            var siblings = [Pair()]
            for _ in 0..<600 {
                if siblings.count < 5, random.chance(5) { siblings.append(siblings[0]) }
                let target = Int(bitPattern: random.below(Cardinal(UInt(siblings.count))))
                let agrees = siblings[target].step(&random)
                #expect(agrees)
                #expect(siblings.allSatisfy { $0.holds })
            }
        }

        @Test(arguments: Model.seeds(default: [0xD1C_0011, 0xD1C_0012, 0xD1C_0013, 0xD1C_0014]))
        func `merging agrees with the standard library's dictionary`(seed: UInt64) {
            var random = Model.Random(seed: seed)
            for steps in 0..<40 {
                let left = Pair(steps: steps * 3, &random)
                var right = random.chance(50) ? left : Pair(steps: 40, &random)
                for _ in 0..<steps % 5 { _ = right.step(&random) }
                let merged = left.dictionary.merging(right.dictionary) { key, left, right in
                    key.id + left * 100 + right * 10_000
                }
                var model = right.model
                for (id, value) in left.model {
                    let other = right.model[id, default: value]
                    model[id] = other == value ? value : id + value * 100 + other * 10_000
                }
                #expect(Pair(dictionary: merged, model: model).holds)
            }
        }
    }
#endif
