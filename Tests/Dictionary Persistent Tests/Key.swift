#if Persistent
    struct Key {
        let id: Int
        let group: Int
        let comparisons: Comparisons?

        init(_ id: Int, per group: Int = 1, comparisons: Comparisons? = nil) {
            self.id = id
            self.group = id / group
            self.comparisons = comparisons
        }
    }

    extension Key: Hashable {

        static func == (lhs: Self, rhs: Self) -> Bool {
            lhs.comparisons?.count += 1
            return lhs.id == rhs.id
        }

        func hash(into hasher: inout Hasher) {
            hasher.combine(group)
        }
    }
#endif
