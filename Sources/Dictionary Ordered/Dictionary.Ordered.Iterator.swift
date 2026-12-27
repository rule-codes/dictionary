public import Buffer
public import Index
public import Span
public import Store
public import Tagged

extension __DictionaryOrdered
where S: Copyable & Store.`Protocol` & Buffer.`Protocol` & Span.`Protocol`, S.Element: Copyable {

    // UNFROZEN: its state is how iteration walks the store, which may change.
    public struct Iterator: Swift::IteratorProtocol {
        @usableFromInline
        let base: __DictionaryOrdered<S>

        @usableFromInline
        var position: Index::Index<S.Element>

        @inlinable
        init(base: __DictionaryOrdered<S>) {
            self.base = base
            self.position = .zero
        }
    }
}

extension __DictionaryOrdered.Iterator {

    @inlinable
    public mutating func next() -> S.Element? {
        guard position < base.store.count.map(Ordinal.init) else { return nil }
        defer { position = position.successor.saturating() }
        return base.store.span[Int(bitPattern: position)]
    }
}
