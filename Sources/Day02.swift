import Foundation

public struct Day02: AdventDay {

    public let data: String

    let distances: [Path: Int]
    let instructions: [Character]

    public init(data: String) {
        self.data = data
        self.instructions = Array(data.trimmingCharacters(in: .whitespacesAndNewlines))
        self.distances = Self.computeAllDistances(in: "roygbv")
    }

    struct Path: Hashable {
        let start: Character
        let end: Character
    }

    static func computeAllDistances(in colors: String) -> [Path: Int] {
        let colors = Array(colors)
        let wrapAroundColors = colors + colors
        var distances = [Path: Int]()
        for indexA in 0..<colors.count {
            for indexB in (indexA + 1)..<(colors.count + indexA + 1) {
                let path = Path(
                    start: colors[indexA],
                    end: wrapAroundColors[indexB]
                )
                distances[path] = indexB - indexA
            }
        }
        return distances
    }

    func totalDistance(for program: [Character]) -> Int {
        var totalDistance = 0
        var currentWaypoint: Character = "r"
        for nextWaypoint in program {
            let path = Path(start: currentWaypoint, end: nextWaypoint)
            totalDistance += distances[path]!
            currentWaypoint = nextWaypoint
        }
        return totalDistance
    }

    func part1() -> Any {
        return totalDistance(for: instructions)
    }

    func part2() -> Any {
        var available = [Character: Int]()
        for instruction in instructions {
            available[instruction, default: 0] += 1
        }
        var rearrangedProgram = [Character]()
        while available.values.reduce(0, +) > 0 {
            var currentWaypoint: Character = "r"
            for targetDistance in (1...6).reversed() {
                let targetWaypoint = distances.first(where: {
                    $0.value == targetDistance && $0.key.start == currentWaypoint
                })!.key.end
                guard available[targetWaypoint, default: 0] != 0 else {
                    continue
                }
                available[targetWaypoint, default: 0] -= 1
                currentWaypoint = targetWaypoint
                rearrangedProgram.append(targetWaypoint)
                break
            }
        }
        return totalDistance(for: rearrangedProgram)
    }
}
