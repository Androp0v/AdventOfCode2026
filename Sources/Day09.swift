import Algorithms

public struct Day09: AdventDay {

    public let data: String

    enum Direction {
        case up
        case down
        case left
        case right
    }

    enum Connection: Character, CustomStringConvertible {
        case obstruction = "#"
        case damaged = "."
        case vertical = "|"
        case horizontal = "-"
        case downRight = "F"
        case downLeft = "7"
        case upRight = "L"
        case upLeft = "J"

        var description: String {
            "\(self.rawValue)"
            /*
            switch self {
            case .obstruction:
                "#"
            case .damaged:
                "·"
            case .vertical:
                "│"
            case .horizontal:
                "─"
            case .downRight:
                "┌"
            case .downLeft:
                "┐"
            case .upRight:
                "└"
            case .upLeft:
                "┘"
            }
             */
        }

        var microsecondsToPrint: Int {
            switch self {
            case .obstruction:
                0
            case .damaged:
                0
            case .vertical:
                2
            case .horizontal:
                3
            case .downRight:
                5
            case .downLeft:
                7
            case .upRight:
                11
            case .upLeft:
                13
            }
        }
    }

    let grid: [[Connection]]

    func stringFromGrid(_ grid: [[Connection]]) -> String {
        grid.map { line in
            line.map(\.description).joined()
        }
        .joined(separator: "\n")
    }

    func printGrid(_ grid: [[Connection]]) {
        print(stringFromGrid(grid))
    }

    func upFrom(i: Int, j: Int, in grid: [[Connection]]) -> Connection? {
        guard i > 0 else {
            return nil
        }
        return grid[i - 1][j]
    }

    func downFrom(i: Int, j: Int, in grid: [[Connection]]) -> Connection? {
        guard i < (grid.count - 1) else {
            return nil
        }
        return grid[i + 1][j]
    }

    func leftFrom(i: Int, j: Int, in grid: [[Connection]]) -> Connection? {
        guard j > 0 else {
            return nil
        }
        return grid[i][j - 1]
    }

    func rightFrom(i: Int, j: Int, in grid: [[Connection]]) -> Connection? {
        guard j < (grid[0].count - 1) else {
            return nil
        }
        return grid[i][j + 1]
    }

    public init(data: String) {
        self.data = data
        self.grid = data
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .split(separator: "\n")
            .map { line in
                line.map { character in
                    Connection(rawValue: character)!
                }
            }
    }

    @discardableResult
    func changeGrid(_ grid: inout [[Connection]]) -> Int {
        var changeCount = 0
        for i in 0..<grid.count {
            for j in 0..<grid[0].count {

                guard grid[i][j] == .damaged else {
                    // Non-damaged tiles can't be changed.
                    continue
                }

                let up = upFrom(i: i, j: j, in: grid)
                let down = downFrom(i: i, j: j, in: grid)
                let left = leftFrom(i: i, j: j, in: grid)
                let right = rightFrom(i: i, j: j, in: grid)

                // Is it a upper-left corner?
                if right.isHorizontal(from: .left) && down.isVertical(from: .up) {
                    if !left.isHorizontal(from: .right) && !up.isVertical(from: .down) {
                        grid[i][j] = .downRight
                        changeCount += 1
                        continue
                    }
                }
                if up.isObstructed(from: .down) && left.isObstructed(from: .right) {
                    if down.isDamaged || down.isVertical(from: .up) {
                        if right.isDamaged || right.isHorizontal(from: .left) {
                            grid[i][j] = .downRight
                            changeCount += 1
                            continue
                        }
                    }
                }
                // Is it a upper-right corner?
                if left.isHorizontal(from: .right) && down.isVertical(from: .up) {
                    if !right.isHorizontal(from: .left) && !up.isVertical(from: .down) {
                        grid[i][j] = .downLeft
                        changeCount += 1
                        continue
                    }
                }
                if up.isObstructed(from: .down) && right.isObstructed(from: .left) {
                    if down.isDamaged || down.isVertical(from: .up) {
                        if left.isDamaged || left.isHorizontal(from: .right) {
                            grid[i][j] = .downLeft
                            changeCount += 1
                            continue
                        }
                    }
                }
                // Is it a bottom-left corner?
                if right.isHorizontal(from: .left) && up.isVertical(from: .down) {
                    if !left.isHorizontal(from: .right) && !down.isVertical(from: .up) {
                        grid[i][j] = .upRight
                        changeCount += 1
                        continue
                    }
                }
                if down.isObstructed(from: .up) && left.isObstructed(from: .right) {
                    if up.isDamaged || up.isVertical(from: .down) {
                        if right.isDamaged || right.isHorizontal(from: .left) {
                            grid[i][j] = .upRight
                            changeCount += 1
                            continue
                        }
                    }
                }
                // Is it a bottom-right corner?
                if left.isHorizontal(from: .right) && up.isVertical(from: .down) {
                    if !right.isHorizontal(from: .left) && !down.isVertical(from: .up) {
                        grid[i][j] = .upLeft
                        changeCount += 1
                        continue
                    }
                }
                if down.isObstructed(from: .up) && right.isObstructed(from: .left) {
                    if up.isDamaged || up.isVertical(from: .down) {
                        if left.isDamaged || left.isHorizontal(from: .right) {
                            grid[i][j] = .upLeft
                            changeCount += 1
                            continue
                        }
                    }
                }

                // Is it a horizontal piece?
                if left.isHorizontal(from: .right) && right.isHorizontal(from: .left) {
                    grid[i][j] = .horizontal
                    changeCount += 1
                    continue
                }
                if left.isHorizontal(from: .right) || right.isHorizontal(from: .left) {
                    if up.isObstructed(from: .down) && down.isObstructed(from: .up) {
                        grid[i][j] = .horizontal
                        changeCount += 1
                        continue
                    }
                }
                if (up.isSomewhatHorizontal || up.isObstructed(from: .down))
                    && ((down.isSomewhatHorizontal) || down.isObstructed(from: .up))
                {
                    if !up.isVertical(from: .down) && !down.isVertical(from: .up) {
                        // "Squished" between two horizontal plates.
                        grid[i][j] = .horizontal
                        changeCount += 1
                        continue
                    }
                }

                // Is it a vertical piece?
                if up.isVertical(from: .down) && down.isVertical(from: .up) {
                    grid[i][j] = .vertical
                    changeCount += 1
                    continue
                }
                if up.isVertical(from: .down) || down.isVertical(from: .up) {
                    if left.isObstructed(from: .right) && right.isObstructed(from: .left) {
                        grid[i][j] = .vertical
                        changeCount += 1
                        continue
                    }
                }
                if (left.isSomewhatVertical || left.isObstructed(from: .right))
                    && (right.isSomewhatVertical || right.isObstructed(from: .left))
                {
                    if !left.isHorizontal(from: .right) && !right.isHorizontal(from: .left) {
                        // "Squished" between two vertical plates.
                        grid[i][j] = .vertical
                        changeCount += 1
                        continue
                    }
                }
            }
        }
        return changeCount
    }

    func timeToPrint(_ grid: [[Connection]]) -> Int {
        var total = 0

        for i in 0..<grid.count {
            for j in 0..<grid[0].count {
                total += grid[i][j].microsecondsToPrint * (1 + i + (1000 * j))
            }
        }

        return total
    }

    func evolveUntilDeduced(grid: inout [[Connection]], debug: Bool) {
        if debug {
            printGrid(grid)
            print("\n", terminator: "")
        }

        var step = 0
        var lastChangeCount = 0
        repeat {
            lastChangeCount = changeGrid(&grid)
            if debug {
                print("Step \(step + 1)\n")
                printGrid(grid)
                print("\n", terminator: "")
            }
            step += 1
        } while lastChangeCount != 0
    }

    // Replace this with your solution for the first part of the day's challenge.
    func part1() -> Any {
        var grid = self.grid
        evolveUntilDeduced(grid: &grid, debug: true)
        return timeToPrint(grid)
    }

    // Replace this with your solution for the second part of the day's challenge.
    func part2() -> Any {
        return 32000
    }
}

fileprivate extension Optional<Day09.Connection> {

    func isObstructed(from direction: Day09.Direction) -> Bool {
        switch self {
        case .obstruction, .none:
            true
        case .damaged:
            false
        case .vertical:
            switch direction {
            case .up, .down:
                false
            case .left, .right:
                true
            }
        case .horizontal:
            switch direction {
            case .up, .down:
                true
            case .left, .right:
                false
            }
        case .downRight:
            switch direction {
            case .up, .left:
                true
            case .down, .right:
                false
            }
        case .downLeft:
            switch direction {
            case .up, .right:
                true
            case .down, .left:
                false
            }
        case .upRight:
            switch direction {
            case .down, .left:
                true
            case .up, .right:
                false
            }
        case .upLeft:
            switch direction {
            case .down, .right:
                true
            case .up, .left:
                false
            }
        }
    }

    var isDamaged: Bool {
        guard case .damaged = self else {
            return false
        }
        return true
    }

    var isSomewhatHorizontal: Bool {
        return self.isHorizontal(from: .left) || self.isHorizontal(from: .right)
    }

    func isHorizontal(from direction: Day09.Direction) -> Bool {
        switch self {
        case .obstruction, .damaged, .vertical, .none:
            false
        case .horizontal:
            true
        case .downRight, .upRight:
            switch direction {
            case .up, .down, .right:
                true
            case .left:
                false
            }
        case .downLeft, .upLeft:
            switch direction {
            case .up, .down, .left:
                true
            case .right:
                false
            }
        }
    }

    var isSomewhatVertical: Bool {
        return self.isVertical(from: .up) || self.isVertical(from: .down)
    }

    func isVertical(from direction: Day09.Direction) -> Bool {
        switch self {
        case .obstruction, .damaged, .horizontal, .none:
            false
        case .vertical:
            true
        case .downRight, .downLeft:
            switch direction {
            case .down, .left, .right:
                true
            case .up:
                false
            }
        case .upRight, .upLeft:
            switch direction {
            case .up, .left, .right:
                true
            case .down:
                false
            }
        }
    }
}
