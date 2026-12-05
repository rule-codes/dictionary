public import Buffer

extension __DictionaryOrdered where S: ~Copyable {

    @available(*, deprecated, renamed: "Buffer.Retention")
    public typealias Retention = __BufferRetention
}
