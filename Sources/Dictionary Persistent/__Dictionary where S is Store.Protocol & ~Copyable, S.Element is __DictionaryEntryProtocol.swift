#if Persistent
    public import Dictionary
    public import Store

    extension __Dictionary where S: Store.`Protocol` & ~Copyable, S.Element: __DictionaryEntryProtocol {

        public typealias Persistent = __DictionaryPersistent<S.Element.Key, S.Element.Value>
    }
#endif
