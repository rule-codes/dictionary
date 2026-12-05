extension __DictionaryOrdered where S: ~Copyable {

    /// Whether removing every entry keeps the dictionary's capacity or releases it.
    public enum Retention: Sendable, Hashable {
        case kept
        case released
    }
}
