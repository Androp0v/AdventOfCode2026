import Foundation
import OrderedCollections

public struct Day01: AdventDay {

    public let data: String
    public let values: [Int]
    public var counts: OrderedDictionary<Int, Int>

    public init(data: String) {
        self.data = data
        self.values = data.split(separator: "\n").map {
            Int($0)!
        }
        var counts = OrderedDictionary<Int, Int>()
        for value in values {
            counts[value, default: 0] += 1
        }
        counts.sort(by: { $0.value > $1.value })
        self.counts = counts
    }

    // Replace this with your solution for the first part of the day's challenge.
    func part1() -> Any {
        return counts.keys.prefix(3).reduce(1, *)
    }

    // Replace this with your solution for the second part of the day's challenge.
    func part2() -> Any {
        return counts.keys.suffix(3).reduce(1, *)
    }
}
