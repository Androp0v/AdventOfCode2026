import Algorithms
import DequeModule

public struct Day08: AdventDay {

    public let data: String

    let seed: [Character]
    let start: Int
    let length: Int

    public init(data: String) {
        self.data = data
        let lines = data.split(separator: "\n")
        self.seed = Array(lines[0].split(separator: ": ")[1])
        self.start = Int(lines[1].split(separator: ": ")[1])!
        self.length = Int(lines[2].split(separator: ": ")[1])!
    }

    func extend(_ currentPass: inout [Character], step: Int) {
        currentPass.append(
            contentsOf: currentPass.dropFirst(step).prefix(step + 1).reversed()
        )
    }

    func part1() -> Any {
        var currentPass = seed
        var step = 0
        while currentPass.count < (start + length) {
            extend(&currentPass, step: step)
            step += 1
        }

        return String(currentPass.dropFirst(start - 1).prefix(length))
    }

    func extendV2(_ workingString: inout [Character], step: Int) {
        for index in 0..<(step + 1) {
            workingString.append(workingString[2 * step - index])
        }
    }

    func iterationsNeededToReach(length: Int, from seed: [Character]) -> Int {
        func newLength(step: Int, length: Int) -> Int {
            length + (step + 1)
        }
        var tmpLength = seed.count
        var step = 0
        while tmpLength < length {
            tmpLength = newLength(step: step, length: tmpLength)
            step += 1
        }
        return step
    }

    func lengthOf(iteration: Int, seedLength: Int) -> Int {
        var length = seedLength
        for i in 0...iteration {
            length += i
        }
        return length
    }

    struct CustomRange: CustomStringConvertible {
        let start: Int
        let end: Int

        var description: String {
            "\(start)...\(end)"
        }
    }

    func rangeInPreviousIteration(
        _ range: CustomRange,
        currentIteration: Int,
        seedLength: Int
    ) -> CustomRange {
        let previousIteration = currentIteration - 1
        let previousLength = lengthOf(
            iteration: currentIteration - 1,
            seedLength: seedLength
        )

        let startInTrailing = range.start - previousLength
        let endInTrailing = range.end - previousLength

        let reversedStartInTrailing = previousIteration - startInTrailing
        let reversedEndInTrailing = previousIteration - endInTrailing

        let startInPrevious = previousIteration + reversedStartInTrailing
        let endInPrevious = previousIteration + reversedEndInTrailing

        return CustomRange(start: startInPrevious, end: endInPrevious)
    }

    func part2() -> Any {
        
        let newStart = start + 100_000_000_000_000

        let requiredIterations = iterationsNeededToReach(
            length: newStart + length,
            from: seed
        )

        let range = CustomRange(
            start: newStart - 1,
            end: newStart + length - 1 - 1
        )
        let iteration = requiredIterations

        print("Looking for range \(range) in iteration \(iteration)")
        let newRange = rangeInPreviousIteration(
            range,
            currentIteration: iteration,
            seedLength: seed.count
        )
        print("Equivalent to range \(newRange) in iteration \(iteration - 1)")

        let max = max(newRange.start, newRange.end)
        let minIteration = iterationsNeededToReach(length: max, from: seed)

        print("Also equivalent to range \(newRange) in iteration \(minIteration)")

        // Compute up to minIteration
        var currentPass = seed
        var step = 0
        while step <= minIteration {
            if step % 100 == 0 {
                print("  Iteration \(step)")
            }
            extendV2(&currentPass, step: step)
            step += 1
        }

        // Extract from minimal string
        if newRange.start < newRange.end {
            return String(currentPass[newRange.start...newRange.end])
        } else {
            return String(currentPass[newRange.end...newRange.start].reversed())
        }
    }
}
