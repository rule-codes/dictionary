# dictionary

Use this package when you need a hash map whose keys and values may be ~Copyable, with the copy behaviour chosen by the store.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/dictionary", branch: "main")`
- `.product(name: "Dictionary", package: "dictionary")`
- `.product(name: "Dictionary Ordered", package: "dictionary")`
- `.product(name: "Dictionary Persistent", package: "dictionary")`, which needs `traits: ["Persistent"]` on the `.package` line

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Dictionary` (library)
- `Dictionary Ordered` (library)
- `Dictionary Persistent` (library)

## Traits

- `Persistent`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Dictionary

- `Dictionary` (typealias)
- `__Dictionary` (struct)
- `__Dictionary.Entry` (typealias)
- `__DictionaryEntry` (struct)

### Dictionary_Ordered

- `__Dictionary.Ordered` (typealias)
- `__DictionaryOrdered` (struct)
- `__DictionaryOrdered.Element` (typealias)
- `__DictionaryOrdered.Entry` (typealias)
- `__DictionaryOrdered.Iterator` (struct)
- `__DictionaryOrdered.Shared` (typealias)

### Dictionary_Persistent

- `__Dictionary.Persistent` (typealias)
- `__DictionaryPersistent` (struct)
- `__DictionaryPersistent.Entry` (typealias)
- `__DictionaryPersistent.Iterator` (struct)
