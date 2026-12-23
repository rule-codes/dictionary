#if Persistent
    import Buffer_Test_Support
    import Cardinal
    import Dictionary_Persistent
    import Ordinal

    struct Pair {
        var dictionary = __DictionaryPersistent<Key, Int>()
        var model: [Int: Int] = [:]
    }

    extension Pair {

        init(steps: Int, _ random: inout Model.Random) {
            for _ in 0..<steps { _ = step(&random) }
        }

        var holds: Bool {
            Int(bitPattern: dictionary.count) == model.count
                && dictionary.isEmpty == model.isEmpty
                && Swift::Dictionary(uniqueKeysWithValues: dictionary.map { ($0.key.id, $0.value) }) == model
                && (0..<64).allSatisfy {
                    dictionary[Key($0, per: 4)] == model[$0]
                        && dictionary.contains(key: Key($0, per: 4)) == (model[$0] != nil)
                }
        }

        mutating func step(_ random: inout Model.Random) -> Bool {
            let id = Int(bitPattern: random.below(64))
            let key = Key(id, per: 4)
            let value = Int(bitPattern: random.below(4))
            switch Int(bitPattern: random.below(10)) {
            case 0..<5:
                return dictionary.insert(key: key, value: value) == model.updateValue(value, forKey: id)

            case 5..<7:
                let before = model[id]
                model[id]? += value
                return dictionary.modify(forKey: key) { held in
                    defer { held += value }
                    return held
                } == before

            case 7:
                dictionary[key] = value
                model[id] = value
                return true

            default:
                return dictionary.remove(forKey: key) == model.removeValue(forKey: id)
            }
        }
    }
#endif
