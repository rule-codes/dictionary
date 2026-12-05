public import Buffer

extension __Dictionary where S: ~Copyable {

    @available(*, deprecated, renamed: "Buffer.Retention")
    public typealias Retention = __BufferRetention
}
