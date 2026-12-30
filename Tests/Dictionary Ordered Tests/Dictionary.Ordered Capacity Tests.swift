import Dictionary
import Dictionary_Ordered
import Hash_Table
import Index
import Tagged
import Testing

private typealias MoveOrdered<K: Swift::Hashable & ~Copyable, V: ~Copyable> = Dictionary<K, V>.Ordered

@Suite
struct `Dictionary.Ordered Capacity Tests` {

    @Test
    func `a capacity past the address space is refused before a dictionary is made`() {
        #expect(throws: (any Swift.Error).self) {
            _ =
                MoveOrdered<Int, Int>(minimumCapacity: try .init(Index<__DictionaryEntry<Int, Int>>.Count(UInt(Int.max))))
                .count
        }
    }
}
