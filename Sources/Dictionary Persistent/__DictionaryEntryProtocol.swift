#if Persistent
    public import Dictionary

    public protocol __DictionaryEntryProtocol {

        associatedtype Key: Swift::Hashable

        associatedtype Value
    }

    extension __DictionaryEntry: __DictionaryEntryProtocol {}
#endif
