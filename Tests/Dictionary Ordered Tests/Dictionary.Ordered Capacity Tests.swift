import Dictionary
import Dictionary_Ordered
import Hash_Table
import Index
import Tagged
import Testing

@Suite
struct `Dictionary.Ordered Capacity Tests` {

    @Test
    func `a capacity past the address space is refused before a dictionary is made`() {
        #expect(throws: (any Swift.Error).self) {
            _ =
                Dictionary<Int, Int>
                .Ordered(minimumCapacity: try .init(Index<__DictionaryEntry<Int, Int>>.Count(UInt(Int.max))))
                .count
        }
    }
}
