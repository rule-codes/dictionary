import Buffer
import Buffer_Linear
import Buffer_Sharing
import Buffer_Test_Support
import Dictionary
import Dictionary_Ordered
import Hash_Table
import Hash_Table_Indexed
import Index
import Memory
import Ordinal
import Storage
import Tagged
import Testing

private struct Generator: RandomNumberGenerator {
    var random: Model.Random

    mutating func next() -> UInt64 { random.next() }

    mutating func below(_ bound: Int) -> Int { Int.random(in: 0..<bound, using: &self) }
}

private func slot<E: ~Copyable & ~Escapable>(_ number: Int) -> Index<E> {
    Index<E>(_unchecked: Ordinal(UInt(number)))
}

private enum Operation: CaseIterable {
    case insert, insertHeld, remove, removeRange, removeWhere
    case swap, move, sort, reverse, shuffle, partition, replace
}

private struct Key: Swift::Hashable {
    let id: Int

    func hash(into hasher: inout Hasher) { hasher.combine(id / 4) }
}

private struct Entry: Swift::Comparable {
    let id: Int
    var note = 0

    var key: Key { Key(id: id) }

    static func < (lhs: Entry, rhs: Entry) -> Bool { lhs.id < rhs.id }
}

private typealias Column = Hash.Indexed<
    Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<Key, Int>>>.Linear
>
private typealias Unique = __DictionaryOrdered<Column>
private typealias Shared = __DictionaryOrdered<Buffer<Column>.Shared>

private struct UniqueStream: ~Copyable {
    var held = Unique()
    var model: [Entry] = []
    var generator: Generator
    var next = 0
}

extension UniqueStream {
    mutating func apply(_ operation: Operation) -> Bool {
        let place = generator.below(model.count + 1)
        if operation == .insert {
            let key = Entry(id: next)
            next += 1
            model.insert(key, at: place)
            return held.insert(key: key.key, value: key.note, at: slot(place)) == nil
        }
        guard !model.isEmpty else { return true }
        let first = generator.below(model.count)
        let second = generator.below(model.count)
        switch operation {
        case .insert:
            return false

        case .insertHeld:
            let note = model[first].note
            model[first].note = -1
            return held.insert(key: model[first].key, value: -1, at: slot(place)) == note

        case .remove:
            return held.remove(at: slot(first))?.key == model.remove(at: first).key

        case .removeRange:
            let bounds = min(first, place)..<max(first, place)
            model.removeSubrange(bounds)
            return held.remove(in: slot(bounds.lowerBound)..<slot(bounds.upperBound))

        case .removeWhere:
            let remainder = generator.below(7)
            held.removeAll { key, _ in key.id % 7 == remainder }
            model.removeAll { $0.id % 7 == remainder }

        case .swap:
            model.swapAt(first, second)
            return held.swap(at: slot(first), with: slot(second))

        case .move:
            model.insert(model.remove(at: first), at: second)
            return held.move(at: slot(first), to: slot(second))

        case .sort:
            held.sort { $0.key.id > $1.key.id }
            model.sort { $0.id > $1.id }

        case .reverse:
            held.reverse()
            model.reverse()

        case .shuffle:
            held.shuffle(using: &generator)
            return adopt(from: 0)

        case .partition:
            let pivot = held.partition { key, _ in key.id % 3 == 0 }
            let kept = model.filter { $0.id % 3 != 0 }
            model = kept + model.filter { $0.id % 3 == 0 }
            return pivot == slot(kept.count) && adopt(from: kept.count)

        case .replace:
            let note = model[first].note
            model[first].note += 1
            let entry = __DictionaryEntry(key: model[first].key, value: model[first].note)
            return held.replace(at: slot(first), with: entry)?.value == note
        }
        return true
    }

    func order() -> [Entry] {
        var order: [Entry] = []
        held.forEach { order.append(Entry(id: $0.id, note: $1)) }
        return order
    }

    mutating func adopt(from start: Int) -> Bool {
        let order = order()
        guard order.count == model.count, order[start...].sorted() == model[start...].sorted() else { return false }
        model.replaceSubrange(start..., with: order[start...])
        return true
    }

    func isCoherent() -> Bool {
        guard order().map({ [$0.id, $0.note] }) == model.map({ [$0.id, $0.note] }) else { return false }
        for (offset, key) in model.enumerated() {
            let position = held.index(forKey: key.key)
            guard position == slot(offset) else { return false }
        }
        return true
    }
}

private struct SharedStream: ~Copyable {
    var held = Shared()
    var model: [Entry] = []
    var generator: Generator
    var next = 0
}

extension SharedStream {
    mutating func apply(_ operation: Operation) -> Bool {
        let place = generator.below(model.count + 1)
        if operation == .insert {
            let key = Entry(id: next)
            next += 1
            model.insert(key, at: place)
            return held.insert(key: key.key, value: key.note, at: slot(place)) == nil
        }
        guard !model.isEmpty else { return true }
        let first = generator.below(model.count)
        let second = generator.below(model.count)
        switch operation {
        case .insert:
            return false

        case .insertHeld:
            let note = model[first].note
            model[first].note = -1
            return held.insert(key: model[first].key, value: -1, at: slot(place)) == note

        case .remove:
            return held.remove(at: slot(first))?.key == model.remove(at: first).key

        case .removeRange:
            let bounds = min(first, place)..<max(first, place)
            model.removeSubrange(bounds)
            return held.remove(in: slot(bounds.lowerBound)..<slot(bounds.upperBound))

        case .removeWhere:
            let remainder = generator.below(7)
            held.removeAll { key, _ in key.id % 7 == remainder }
            model.removeAll { $0.id % 7 == remainder }

        case .swap:
            model.swapAt(first, second)
            return held.swap(at: slot(first), with: slot(second))

        case .move:
            model.insert(model.remove(at: first), at: second)
            return held.move(at: slot(first), to: slot(second))

        case .sort:
            held.sort { $0.key.id > $1.key.id }
            model.sort { $0.id > $1.id }

        case .reverse:
            held.reverse()
            model.reverse()

        case .shuffle:
            held.shuffle(using: &generator)
            return adopt(from: 0)

        case .partition:
            let pivot = held.partition { key, _ in key.id % 3 == 0 }
            let kept = model.filter { $0.id % 3 != 0 }
            model = kept + model.filter { $0.id % 3 == 0 }
            return pivot == slot(kept.count) && adopt(from: kept.count)

        case .replace:
            let note = model[first].note
            model[first].note += 1
            let entry = __DictionaryEntry(key: model[first].key, value: model[first].note)
            return held.replace(at: slot(first), with: entry)?.value == note
        }
        return true
    }

    func order() -> [Entry] {
        var order: [Entry] = []
        held.forEach { order.append(Entry(id: $0.id, note: $1)) }
        return order
    }

    mutating func adopt(from start: Int) -> Bool {
        let order = order()
        guard order.count == model.count, order[start...].sorted() == model[start...].sorted() else { return false }
        model.replaceSubrange(start..., with: order[start...])
        return true
    }

    func isCoherent() -> Bool {
        guard order().map({ [$0.id, $0.note] }) == model.map({ [$0.id, $0.note] }) else { return false }
        for (offset, key) in model.enumerated() {
            let position = held.index(forKey: key.key)
            guard position == slot(offset) else { return false }
        }
        return true
    }
}

@Suite
struct `__DictionaryOrdered Tests` {

    @Test(arguments: Model.seeds(default: [0x5EED_0001, 0xC0FF_EE42]))
    func `every edit by position agrees with an array, and every key is found after it`(seed: UInt64) {
        var stream = UniqueStream(generator: Generator(random: Model.Random(seed: seed)))
        for step in 0..<300 {
            let drawn = stream.generator.below(Operation.allCases.count * 2)
            let operation = drawn < Operation.allCases.count ? Operation.allCases[drawn] : .insert
            let agrees = stream.apply(operation)
            let isCoherent = stream.isCoherent()
            #expect(agrees && isCoherent, "step \(step), \(operation)")
            guard agrees, isCoherent else { return }
        }
    }

    @Test(arguments: Model.seeds(default: [0x5EED_0001, 0xC0FF_EE42]))
    func `every edit by position of a shared dictionary agrees with an array and leaves its copy as it was`(seed: UInt64) {
        var stream = SharedStream(generator: Generator(random: Model.Random(seed: seed)))
        for step in 0..<300 {
            let drawn = stream.generator.below(Operation.allCases.count * 2)
            let operation = drawn < Operation.allCases.count ? Operation.allCases[drawn] : .insert
            let copy = SharedStream(held: stream.held, model: stream.model, generator: stream.generator)
            let agrees = stream.apply(operation)
            let isCoherent = stream.isCoherent() && copy.isCoherent()
            #expect(agrees && isCoherent, "step \(step), \(operation)")
            guard agrees, isCoherent else { return }
        }
    }

    @Test
    func `shuffle gives another order of the same entries, the same for both columns`() {
        var direct = Unique()
        var shared = Shared()
        for id in 0..<20 {
            direct.insert(key: Key(id: id), value: -id)
            shared.insert(key: Key(id: id), value: -id)
        }
        var first = Generator(random: Model.Random(seed: 0x5EED))
        var second = first
        direct.shuffle(using: &first)
        shared.shuffle(using: &second)
        var ids: [Int] = []
        direct.forEach { key, value in
            #expect(value == -key.id)
            ids.append(key.id)
        }
        #expect(ids != Array(0..<20))
        #expect(ids.sorted() == Array(0..<20))
        #expect(shared.map(\.key.id) == ids)
    }

    @Test
    func `an insert in place keeps the capacity while some is left`() {
        var made = Unique(minimumCapacity: .init(clamping: 16))
        let capacity = made.capacity
        var next = 0
        while made.count < capacity {
            made.insert(key: Key(id: next), value: 0, at: .zero)
            next += 1
        }
        #expect(made.capacity == capacity)
        #expect(made.key(at: .zero).id == next - 1)
    }

    @Test
    func `an insert at a position tells a new key from one that holds nil`() {
        var made = __DictionaryOrdered<
            Hash.Indexed<
                Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<Int, Int?>>>.Linear
            >
        >()
        made.insert(key: 1, value: nil)
        made.insert(key: 2, value: nil)
        made.insert(key: 2, value: 5, at: .zero)
        #expect(made.index(forKey: 2) == slot(1))
        made.insert(key: 3, value: nil, at: .zero)
        #expect(made.index(forKey: 3) == .zero)
    }
}
