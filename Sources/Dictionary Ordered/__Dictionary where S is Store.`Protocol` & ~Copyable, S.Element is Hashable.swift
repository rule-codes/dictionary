public import Buffer
public import Buffer_Linear
public import Dictionary
public import Hash_Table
public import Hash_Table_Indexed
public import Memory
public import Storage
public import Store

extension __Dictionary where S: Store.`Protocol` & ~Copyable, S.Element: Swift::Hashable {

    public typealias Ordered =
        __DictionaryOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<S.Element>>.Linear>>
}
