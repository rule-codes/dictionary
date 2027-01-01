import Buffer
import Buffer_Linear
import Buffer_Sharing
import Buffer_Test_Support
import Dictionary
import Dictionary_Ordered
import Hash_Table_Indexed
import Hash_Table_Test_Support
import Index
import Memory
import Ordinal
import Standard_Library_Extensions_Test_Support
import Storage
import Tagged
import Testing

private typealias EntryColumn<K: Swift::Hashable & ~Copyable, V: ~Copyable> =
    Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear>

private typealias MoveOrdered<K: Swift::Hashable & ~Copyable, V: ~Copyable> = Dictionary<K, V>.Ordered
private typealias CoWOrdered<K: Swift::Hashable, V> = __DictionaryOrdered<
    Buffer<EntryColumn<K, V>>.Shared
>

private func rank(_ n: UInt) -> Index<__DictionaryEntry<Int, Int>> {
    Index(Ordinal(n))
}

private func isAlone(_ dictionary: consuming CoWOrdered<Int, Int>) -> Bool {
    var store = dictionary.take()
    return store.isUnique
}

enum `Dictionary.Ordered Tests` {}

extension `Dictionary.Ordered Tests` {
    @Suite
    struct `Ordered Column Law Tests` {

        @Test
        func `the shared entry column obeys the seam ledger laws`() {
            let violations = Seam.Ledger.violations(
                makeEmpty: {
                    Buffer<EntryColumn<Int, Int>>.Shared(
                        EntryColumn<Int, Int>(minimumCapacity: .init(clamping: Index<__DictionaryEntry<Int, Int>>.Count(4)))
                    )
                },
                element: { __DictionaryEntry(key: $0, value: $0) }
            )
            #expect(violations.isEmpty, "\(violations)")
        }

        @Test
        func `coherence holds through the ordered surface`() {
            var direct = MoveOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            var i = 0
            while i < 16 {
                direct.insert(key: i &* 3, value: i)
                i += 1
            }
            _ = direct.remove(forKey: 9)
            _ = direct.remove(forKey: 0)
            direct.insert(key: 6, value: 99)
            _ = direct.modify(at: rank(0)) { $0 &+= 1 }
            let violations = coherence(of: direct.take())
            #expect(violations.isEmpty, "\(violations)")
        }
    }
}

private func coherence(of table: borrowing Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<Int, Int>>>.Linear>) -> [String] {
    Hash.Coherence.violations(table)
}

extension `Dictionary.Ordered Tests` {
    @Suite
    struct `Ordered Core Tests` {

        @Test
        func `insert, displaced hand-back, contains, remove, counts`() {
            var d = MoveOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            let isEmpty = d.isEmpty
            #expect(isEmpty)
            let fresh = d.insert(key: 10, value: 100)
            #expect(fresh == nil)
            let displaced = d.insert(key: 10, value: 101)
            #expect(displaced == 100)
            d.insert(key: 20, value: 200)
            d.insert(key: 30, value: 300)
            let has = d.contains(key: 20)
            let hasNot = d.contains(key: 40)
            #expect(has)
            #expect(!hasNot)
            let removed = d.remove(forKey: 20)
            #expect(removed == 200)
            let absent = d.remove(forKey: 20)
            #expect(absent == nil)
            let n = d.count
            #expect(n == Index<__DictionaryEntry<Int, Int>>.Count(2))
        }

        @Test
        func `peek reads; modify mutates in place behind the stable key`() {
            var d = MoveOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            d.insert(key: 1, value: 10)
            let read = d.peek(forKey: 1) { $0 }
            #expect(read == 10)
            let missing = d.peek(forKey: 2) { $0 }
            #expect(missing == nil)
            let old = d.modify(forKey: 1) { value -> Int in
                let was = value
                value += 5
                return was
            }
            #expect(old == 10)
            let now = d.peek(forKey: 1) { $0 }
            #expect(now == 15)
            let absent: Void? = d.modify(forKey: 9) { $0 += 1 }
            #expect(absent == nil)
        }

        @Test
        func `iteration is insertion-ordered across growth, removal, and replacement`() {
            var d = MoveOrdered<Int, Int>(minimumCapacity: .init(clamping: 2))
            var i = 0
            while i < 12 {
                d.insert(key: i, value: i &* 10)
                i += 1
            }
            _ = d.remove(forKey: 5)
            d.insert(key: 3, value: 999)
            var keys: [Int] = []
            d.forEach { key, _ in keys.append(key) }
            #expect(keys == [0, 1, 2, 3, 4, 6, 7, 8, 9, 10, 11])
            let replaced = d.peek(forKey: 3) { $0 }
            #expect(replaced == 999)
        }

        @Test
        func `removeAll empties; reuse works; direct clone detaches`() {
            var d = MoveOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            d.insert(key: 1, value: 10)
            d.insert(key: 2, value: 20)
            var c = d.clone()
            _ = c.remove(forKey: 1)
            let mineHas = d.contains(key: 1)
            let theirsHas = c.contains(key: 1)
            #expect(mineHas)
            #expect(!theirsHas)
            d.removeAll()
            let isEmpty = d.isEmpty
            #expect(isEmpty)
            d.insert(key: 7, value: 70)
            let v7 = d.peek(forKey: 7) { $0 }
            #expect(v7 == 70)
        }
    }
}

extension `Dictionary.Ordered Tests` {
    @Suite
    struct `Ordered Position Tests` {

        @Test
        func `index(forKey:) is the rank; misses are nil`() {
            var d = MoveOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            d.insert(key: 10, value: 1)
            d.insert(key: 20, value: 2)
            d.insert(key: 30, value: 3)
            #expect(d.index(forKey: 10) == rank(0))
            #expect(d.index(forKey: 20) == rank(1))
            #expect(d.index(forKey: 30) == rank(2))
            #expect(d.index(forKey: 40) == nil)
            let zero: Index<Dictionary<Int, Int>.Ordered.Entry> = .zero
            #expect(d.index(forKey: 10) == zero)
        }

        @Test
        func `updates keep rank; removal shifts later ranks down; reinsertion appends`() {
            var d = MoveOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            d.insert(key: 10, value: 1)
            d.insert(key: 20, value: 2)
            d.insert(key: 30, value: 3)
            d.insert(key: 20, value: 22)
            #expect(d.index(forKey: 20) == rank(1))
            _ = d.remove(forKey: 10)
            #expect(d.index(forKey: 20) == rank(0))
            #expect(d.index(forKey: 30) == rank(1))
            d.insert(key: 10, value: 111)
            #expect(d.index(forKey: 10) == rank(2))
            var keys: [Int] = []
            d.forEach { key, _ in keys.append(key) }
            #expect(keys == [20, 30, 10])
        }

        @Test
        func `key(at:), value(at:), entry(at:) read the rank; peek(at:) borrows`() {
            var d = MoveOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            d.insert(key: 7, value: 70)
            d.insert(key: 8, value: 80)
            let k0 = d.key(at: rank(0))
            #expect(k0 == 7)
            let v1 = d.value(at: rank(1))
            #expect(v1 == 80)
            let e = d.entry(at: rank(0))
            #expect(e.key == 7)
            #expect(e.value == 70)
            let borrowed = d.peek(at: rank(1)) { $0 }
            #expect(borrowed == 80)
        }

        @Test
        func `modify(at:) mutates the value; the key keeps its rank`() {
            var d = MoveOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            d.insert(key: 7, value: 70)
            d.insert(key: 8, value: 80)
            let was = d.modify(at: rank(0)) { value -> Int in
                let old = value
                value += 1
                return old
            }
            #expect(was == 70)
            let now = d.value(at: rank(0))
            #expect(now == 71)
            #expect(d.index(forKey: 7) == rank(0))
            let k = d.key(at: rank(0))
            #expect(k == 7)
        }

        @Test(arguments: [3, UInt.max])
        func `the direct column refuses an edit past its last entry and stays as it was`(past: UInt) {
            var d = MoveOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            for key in 7...10 { d.insert(key: key, value: key * 10) }
            _ = d.remove(forKey: 10)
            let modified = d.modify(at: rank(past)) { $0 }
            let replaced = d.replace(at: rank(past), with: __DictionaryEntry(key: 10, value: 0))?.value
            let removed = d.remove(at: rank(past))?.key
            #expect([modified, replaced, removed] == [nil, nil, nil])
            let swapped = [d.swap(at: rank(0), with: rank(past)), d.swap(at: rank(past), with: rank(0))]
            let moved = [d.move(at: rank(0), to: rank(past)), d.move(at: rank(past), to: rank(0))]
            #expect(swapped + moved == [false, false, false, false])
            var pairs: [[Int]] = []
            d.forEach { pairs.append([$0, $1]) }
            #expect(pairs == [[7, 70], [8, 80], [9, 90]])
        }

        @Test
        func `the direct column removes a range up to its end and refuses one that passes it`() {
            var d = MoveOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            for key in 7...9 { d.insert(key: key, value: key * 10) }
            let refused = [d.remove(in: rank(1)..<rank(4)), d.remove(in: rank(4)..<rank(4))]
            #expect(refused == [false, false])
            #expect(d.count == 3)
            let removed = d.remove(in: rank(1)..<rank(3))
            #expect(removed)
            #expect(d.count == 1)
            #expect(d.key(at: rank(0)) == 7)
        }

        @Test
        func `the direct column replaces only an entry of the same key`() {
            var d = MoveOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            d.insert(key: 7, value: 70)
            d.insert(key: 8, value: 80)
            let refused = d.replace(at: rank(0), with: __DictionaryEntry(key: 8, value: 0))?.value
            #expect(refused == nil)
            #expect(d.value(at: rank(0)) == 70)
            let replaced = d.replace(at: rank(0), with: __DictionaryEntry(key: 7, value: 71))?.value
            #expect(replaced == 70)
            #expect(d.value(at: rank(0)) == 71)
        }

        @Test(arguments: [3, UInt.max])
        func `the shared column refuses an edit past its last entry and stays as it was`(past: UInt) {
            var d = CoWOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            for key in 7...10 { d.insert(key: key, value: key * 10) }
            _ = d.remove(forKey: 10)
            let copy = d
            let modified = d.modify(at: rank(past)) { $0 }
            let replaced = d.replace(at: rank(past), with: __DictionaryEntry(key: 10, value: 0))?.value
            let removed = d.remove(at: rank(past))?.key
            #expect([modified, replaced, removed] == [nil, nil, nil])
            let swapped = [d.swap(at: rank(0), with: rank(past)), d.swap(at: rank(past), with: rank(0))]
            let moved = [d.move(at: rank(0), to: rank(past)), d.move(at: rank(past), to: rank(0))]
            #expect(swapped + moved == [false, false, false, false])
            var pairs: [[Int]] = []
            d.forEach { pairs.append([$0, $1]) }
            #expect(pairs == [[7, 70], [8, 80], [9, 90]])
            let isAlone = isAlone(consume d)
            #expect(!isAlone, "a refused edit took a storage of its own")
            #expect(copy.map(\.value) == [70, 80, 90])
        }

        @Test
        func `the shared column removes a range up to its end and refuses one that passes it`() {
            var d = CoWOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            for key in 7...9 { d.insert(key: key, value: key * 10) }
            let refused = [d.remove(in: rank(1)..<rank(4)), d.remove(in: rank(4)..<rank(4))]
            #expect(refused == [false, false])
            #expect(d.count == 3)
            let removed = d.remove(in: rank(1)..<rank(3))
            #expect(removed)
            #expect(d.count == 1)
            #expect(d.key(at: rank(0)) == 7)
        }

        @Test
        func `the shared column replaces only an entry of the same key`() {
            var d = CoWOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            d.insert(key: 7, value: 70)
            d.insert(key: 8, value: 80)
            let refused = d.replace(at: rank(0), with: __DictionaryEntry(key: 8, value: 0))?.value
            #expect(refused == nil)
            #expect(d.value(at: rank(0)) == 70)
            let replaced = d.replace(at: rank(0), with: __DictionaryEntry(key: 7, value: 71))?.value
            #expect(replaced == 70)
            #expect(d.value(at: rank(0)) == 71)
        }

        @Test(.hang)
        func `a read at the count stops the process on the direct column`() async {
            await #expect(processExitsWith: .failure) {
                var d = MoveOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
                d.insert(key: 7, value: 70)
                _ = d.key(at: rank(1))
            }
            await #expect(processExitsWith: .failure) {
                var d = MoveOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
                d.insert(key: 7, value: 70)
                _ = d.value(at: rank(1))
            }
            await #expect(processExitsWith: .failure) {
                var d = MoveOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
                d.insert(key: 7, value: 70)
                _ = d.entry(at: rank(1))
            }
            await #expect(processExitsWith: .failure) {
                var d = MoveOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
                d.insert(key: 7, value: 70)
                _ = d.peek(at: rank(1)) { $0 }
            }
        }

        @Test(.hang)
        func `a read at the count stops the process on the shared column`() async {
            await #expect(processExitsWith: .failure) {
                var d = CoWOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
                d.insert(key: 7, value: 70)
                _ = d.key(at: rank(1))
            }
            await #expect(processExitsWith: .failure) {
                var d = CoWOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
                d.insert(key: 7, value: 70)
                _ = d.value(at: rank(1))
            }
            await #expect(processExitsWith: .failure) {
                var d = CoWOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
                d.insert(key: 7, value: 70)
                _ = d.entry(at: rank(1))
            }
            await #expect(processExitsWith: .failure) {
                var d = CoWOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
                d.insert(key: 7, value: 70)
                _ = d.peek(at: rank(1)) { $0 }
            }
        }

        @Test
        func `the positional doors agree on the shared column`() {
            var d = CoWOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            d.insert(key: 10, value: 1)
            d.insert(key: 20, value: 2)
            d.insert(key: 30, value: 3)
            _ = d.remove(forKey: 20)
            #expect(d.index(forKey: 30) == rank(1))
            let k1 = d.key(at: rank(1))
            #expect(k1 == 30)
            let v0 = d.value(at: rank(0))
            #expect(v0 == 1)
            let e = d.entry(at: rank(1))
            #expect(e.key == 30)
            #expect(e.value == 3)
            let borrowed = d.peek(at: rank(0)) { $0 }
            #expect(borrowed == 1)
            var keys: [Int] = []
            d.forEach { key, _ in keys.append(key) }
            #expect(keys == [10, 30])
        }
    }
}

extension `Dictionary.Ordered Tests` {
    @Suite
    struct `Ordered CoW Tests` {

        @Test
        func `an absent key is told from a held one on the shared column`() {
            var d = CoWOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            d.insert(key: 1, value: 10)
            #expect(d.peek(forKey: 2) { $0 } == nil)
            #expect(d.modify(forKey: 2) { $0 } == nil)
            #expect(d.remove(forKey: 2) == nil)
            #expect(d.peek(forKey: 1) { $0 } == 10)
            #expect(d.count == 1)
        }

        @Test
        func `a clone has its storage for itself before anything is written`() {
            var a = CoWOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            a.insert(key: 1, value: 10)
            var copy = a.take()
            let copyIsUnique = copy.isUnique
            #expect(!copyIsUnique)
            var clone = a.clone().take()
            let cloneIsUnique = clone.isUnique
            #expect(cloneIsUnique)
            #expect(clone.count == a.count)
        }

        @Test
        func `a dictionary cleared by code for any key and value can still be copied and written`() {
            func clear<K: Swift::Hashable & ~Copyable, V: ~Copyable>(_ d: inout __DictionaryOrdered<Buffer<EntryColumn<K, V>>.Shared>) {
                d.removeAll()
            }
            var a = CoWOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            a.insert(key: 1, value: 10)
            let held = a
            clear(&a)
            let empty = a
            a.insert(key: 2, value: 20)
            #expect(held.contains(key: 1))
            #expect(empty.isEmpty)
            #expect(a.count == 1)
        }

        @Test
        func `removeAll beside a copy keeps or releases the capacity`() {
            var a = CoWOrdered<Int, Int>(minimumCapacity: .init(clamping: 32))
            a.insert(key: 1, value: 10)
            let reserved = a.capacity
            let b = a
            a.removeAll()
            #expect(a.isEmpty)
            #expect(a.capacity >= reserved)
            a = b
            a.removeAll(capacity: .released)
            #expect(a.isEmpty)
            #expect(a.capacity < reserved)
            #expect(b.count == 1)
        }

        @Test
        func `copies share until mutation; inserts detach through the box`() {
            var a = CoWOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            a.insert(key: 1, value: 10)
            let b = a
            a.insert(key: 2, value: 20)
            let mine = a.count
            let theirs = b.count
            #expect(mine == Index<__DictionaryEntry<Int, Int>>.Count(2))
            #expect(theirs == Index<__DictionaryEntry<Int, Int>>.Count(1))
            let aHas2 = a.contains(key: 2)
            let bHas2 = b.contains(key: 2)
            #expect(aHas2)
            #expect(!bHas2)
        }

        @Test
        func `positional value mutation detaches; the sibling keeps its value and order`() {
            var a = CoWOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            a.insert(key: 1, value: 10)
            a.insert(key: 2, value: 20)
            let b = a
            _ = a.modify(at: rank(0)) { $0 = 11 }
            let mine = a.value(at: rank(0))
            let theirs = b.value(at: rank(0))
            #expect(mine == 11)
            #expect(theirs == 10)
            let keyed = a.modify(forKey: 2) { value -> Int in
                value = 22
                return value
            }
            #expect(keyed == 22)
            let bKept = b.peek(forKey: 2) { $0 }
            #expect(bKept == 20)
        }

        @Test
        func `removal detaches; the sibling keeps the entry; generic clone detaches`() {
            var a = CoWOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            a.insert(key: 1, value: 10)
            a.insert(key: 2, value: 20)
            let b = a
            let removed = a.remove(forKey: 1)
            #expect(removed == 10)
            let bStillHas = b.contains(key: 1)
            #expect(bStillHas)
            #expect(b.index(forKey: 2) == rank(1))
            #expect(a.index(forKey: 2) == rank(0))

            var c = a.clone()
            c.insert(key: 9, value: 90)
            let aHas9 = a.contains(key: 9)
            let cHas9 = c.contains(key: 9)
            #expect(!aHas9)
            #expect(cHas9)
        }

        @Test
        func `removeAll detaches to a fresh box; the sibling is untouched`() {
            var a = CoWOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            a.insert(key: 1, value: 10)
            let b = a
            a.removeAll()
            let aEmpty = a.isEmpty
            let bHas = b.contains(key: 1)
            #expect(aEmpty)
            #expect(bHas)
        }

        @Test
        func `set and the keyed subscript read, replace, and remove; the subscript setter detaches`() {
            var a = CoWOrdered<Int, Int>(minimumCapacity: .init(clamping: 4))
            a.set(1, 10)
            a.set(2, 20)
            a[1] = 11
            let read1 = a[1]
            let readMissing = a[9]
            #expect(read1 == 11)
            #expect(readMissing == nil)
            #expect(a.index(forKey: 1) == rank(0))

            let b = a
            a[1] = nil
            let goneFromA = a[1]
            let keptInB = b[1]
            #expect(goneFromA == nil)
            #expect(keptInB == 11)
            #expect(a.count == Index<__DictionaryEntry<Int, Int>>.Count(1))
        }
    }
}

extension `Dictionary.Ordered Tests` {
    @Suite
    struct `Ordered Teardown Tests` {

        @Test
        func `move-only values flow through and tear down exactly once`() {
            let destroyed = Destroyed()
            do {
                var d = MoveOrdered<Int, OrderedItem>(minimumCapacity: .init(clamping: 4))
                d.insert(key: 1, value: OrderedItem(10, destroyed))
                d.insert(key: 2, value: OrderedItem(20, destroyed))
                if let displaced: OrderedItem = d.insert(key: 1, value: OrderedItem(11, destroyed)) {
                    let id = displaced.id
                    #expect(id == 10)
                } else {
                    Issue.record("expected the displaced value")
                }
                let peeked = d.peek(at: Index(Ordinal(0))) { (item: borrowing OrderedItem) in
                    item.id
                }
                #expect(peeked == 11)
                if let removed: OrderedItem = d.remove(forKey: 2) {
                    let id = removed.id
                    #expect(id == 20)
                } else {
                    Issue.record("expected the removed value")
                }
            }
            let all = destroyed.ids.sorted()
            #expect(all == [10, 11, 20])
        }

        @Test
        func `the boxed move-only lane tears down via the box drain`() {
            let destroyed = Destroyed()
            do {
                var d = __DictionaryOrdered<
                    Buffer<EntryColumn<Int, OrderedItem>>.Shared
                >(minimumCapacity: .init(clamping: 4))
                d.insert(key: 7, value: OrderedItem(70, destroyed))
                d.insert(key: 8, value: OrderedItem(80, destroyed))
                let n = d.count
                #expect(n == Index<__DictionaryEntry<Int, OrderedItem>>.Count(2))
            }
            let all = destroyed.ids.sorted()
            #expect(all == [70, 80])
        }

        @Test
        func `removeAll of the boxed move-only lane tears down every value and keeps or releases the capacity`() {
            let destroyed = Destroyed()
            var d = __DictionaryOrdered<
                Buffer<EntryColumn<Int, OrderedItem>>.Shared
            >(minimumCapacity: .init(clamping: 32))
            let reserved = d.capacity
            d.insert(key: 7, value: OrderedItem(70, destroyed))
            d.insert(key: 8, value: OrderedItem(80, destroyed))
            d.removeAll()
            let ids = destroyed.ids.sorted()
            let kept = d.capacity
            let isEmpty = d.isEmpty
            #expect(ids == [70, 80])
            #expect(isEmpty)
            #expect(kept >= reserved)
            d.removeAll(capacity: .released)
            let released = d.capacity
            #expect(released < reserved)
        }
    }
}

private struct OrderedItem: ~Copyable {
    let id: Int
    let destroyed: Destroyed

    init(_ id: Int, _ destroyed: Destroyed) {
        self.id = id
        self.destroyed = destroyed
    }

    deinit { destroyed.ids.append(id) }
}

extension `Dictionary.Ordered Tests` {
    @Suite
    struct `Ordered Sendable Tests` {

        @Test
        func `sendable composes through both columns`() {
            let a = MoveOrdered<Int, Int>(minimumCapacity: .init(clamping: 1))
            requireSendable(a)
            let b = CoWOrdered<Int, Int>(minimumCapacity: .init(clamping: 1))
            requireSendable(b)
            #expect(Bool(true))
        }
    }
}

private func requireSendable<T: Sendable & ~Copyable>(_ value: borrowing T) {}

extension `Dictionary.Ordered Tests` {
    @Suite
    struct `Sequence Tests` {

        @Test
        func `iteration visits every entry once, in insertion order`() {
            var map = CoWOrdered<String, Int>()
            map.insert(key: "c", value: 3)
            map.insert(key: "a", value: 1)
            map.insert(key: "b", value: 2)
            map.insert(key: "a", value: 10)
            #expect(map.map(\.key) == ["c", "a", "b"])
            #expect(map.map(\.value) == [3, 10, 2])
            #expect(map.underestimatedCount == 3)
        }

        @Test
        func `iteration after a removal skips the removed entry and keeps the order`() {
            var map = CoWOrdered<String, Int>()
            for (key, value) in [("x", 1), ("y", 2), ("z", 3)] {
                map.insert(key: key, value: value)
            }
            _ = map.remove(forKey: "y")
            #expect(map.map(\.key) == ["x", "z"])
        }

        @Test
        func `an iterator sees the entries of the copy it was made from`() {
            var map = CoWOrdered<String, Int>()
            map.insert(key: "x", value: 1)
            var iterator = map.makeIterator()
            map.insert(key: "y", value: 2)
            #expect(iterator.next()?.key == "x")
            #expect(iterator.next() == nil)
        }

        @Test
        func `an empty dictionary iterates nothing`() {
            #expect(Array(CoWOrdered<Int, Int>()).isEmpty)
        }
    }
}

extension `Dictionary.Ordered Tests` {
    @Suite
    struct `Rearranging Tests` {

        @Test
        func `removeAll(where:) removes the matching entries and keeps the order of the rest`() {
            var map = CoWOrdered<String, Int>()
            for (key, value) in [("a", 1), ("b", 2), ("c", 3), ("d", 4)] {
                map.insert(key: key, value: value)
            }
            let copy = map
            map.removeAll { _, value in value % 2 == 0 }
            #expect(map.map(\.key) == ["a", "c"])
            #expect(copy.map(\.key) == ["a", "b", "c", "d"])
        }

        @Test
        func `inserting a new key at a rank puts it there and moves the later entries up`() {
            var map = CoWOrdered<String, Int>()
            for (key, value) in [("a", 1), ("b", 2), ("c", 3)] {
                map.insert(key: key, value: value)
            }
            #expect(map.insert(key: "x", value: 9, at: 1) == nil)
            #expect(map.map(\.key) == ["a", "x", "b", "c"])
            #expect(map["x"] == 9)
        }

        @Test
        func `inserting at a rank past the end appends, and an existing key keeps its rank`() {
            var map = CoWOrdered<String, Int>()
            map.insert(key: "a", value: 1)
            map.insert(key: "b", value: 2, at: 5)
            #expect(map.map(\.key) == ["a", "b"])
            #expect(map.insert(key: "a", value: 10, at: 1) == 1)
            #expect(map.map(\.key) == ["a", "b"])
            #expect(map["a"] == 10)
        }
    }
}
