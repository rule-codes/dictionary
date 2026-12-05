public import Buffer
public import Buffer_Linear
public import Hash_Table_Indexed
public import Hash_Table
public import Memory
public import Storage

public typealias Dictionary<K: Swift::Hashable & ~Copyable, V: ~Copyable> =
    __Dictionary<
        Hash.Indexed<
            Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<K, V>>>.Linear
        >
    >
