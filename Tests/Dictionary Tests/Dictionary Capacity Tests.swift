import Dictionary
import Hash_Table
import Index
import Tagged
import Testing

private typealias MoveDictionary<K: Swift::Hashable & ~Copyable, V: ~Copyable> = Dictionary::Dictionary<K, V>

@Suite
struct `Dictionary Capacity Tests` {

    @Test
    func `a capacity past the address space is refused before a dictionary is made`() {
        #expect(throws: (any Swift.Error).self) {
            _ =
                MoveDictionary<Int, Int>(
                    minimumCapacity: try .init(Index<__DictionaryEntry<Int, Int>>.Count(UInt(Int.max)))
                )
                .count
        }
    }
}
