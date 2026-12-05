public import Buffer
public import Buffer_Linear
public import Dictionary
public import Hash_Table_Indexed
public import Hash_Table
public import Memory
public import Buffer_Sharing
public import Storage
public import Store

extension __Dictionary where S: Store.`Protocol` & ~Copyable, S.Element: Swift::Hashable {

    public typealias Ordered =
        __DictionaryOrdered<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<S.Element>>.Linear>>
}

extension __DictionaryOrdered
where
    S: ~Copyable,
    S: Store.`Protocol` & Buffer.`Protocol`
{

    public typealias Shared = __DictionaryOrdered<Buffer<S>.Shared>
}
