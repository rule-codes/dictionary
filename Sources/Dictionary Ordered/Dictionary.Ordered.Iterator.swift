public import Buffer
public import Span
public import Store

extension __DictionaryOrdered
where S: Copyable & Store.`Protocol` & Buffer.`Protocol` & Span.`Protocol`, S.Element: Copyable {

    // UNFROZEN: its state is how iteration walks the store, which may change.
    public struct Iterator: Swift::IteratorProtocol {
        @usableFromInline
        let base: __DictionaryOrdered<S>

        @usableFromInline
        var position = 0

        @inlinable
        init(base: __DictionaryOrdered<S>) {
            self.base = base
        }
    }
}

extension __DictionaryOrdered.Iterator {

    @inlinable
    public mutating func next() -> S.Element? {
        let span = base.store.span
        guard position < span.count else { return nil }
        let entry = span[position]
        position += 1
        return entry
    }
}
