import Algorithms
import Darwin

public struct Day03: AdventDay {

    public let data: String

    enum Tile {
        case ground
        case tree
    }

    let tiles: [[Tile]]

    public init(data: String) {
        self.data = data
        let lines = data.split(separator: "\n")
        self.tiles = lines.map { line in
            line.map { character in
                switch character {
                case "#":
                    Tile.tree
                case ".":
                    Tile.ground
                default:
                    fatalError()
                }
            }
        }
    }

    func countSquaresFrom(i: Int, j: Int) -> Int {
        let maxSquareSize = min(
            tiles.count - i,
            tiles[0].count - j
        )
        var count = 0
        for size in 1..<maxSquareSize {
            guard tiles[i+size][j] == .tree else {
                continue
            }
            guard tiles[i][j+size] == .tree else {
                continue
            }
            guard tiles[i+size][j+size] == .tree else {
                continue
            }
            count += 1
        }
        return count
    }

    func part1() -> Any {
        var totalSquares = 0
        for i in 0..<tiles.count {
            for j in 0..<tiles[0].count {
                if tiles[i][j] == .tree {
                    totalSquares += countSquaresFrom(i: i, j: j)
                }
            }
        }
        return totalSquares
    }

    func countSquaresIncludingRotatedFrom(i: Int, j: Int) -> Int {
        var count = 0
        for size in 1..<tiles.count {
            guard i+size < tiles.count else {
                continue
            }
            guard j+size < tiles[0].count else {
                continue
            }
            guard tiles[i+size][j] == .tree else {
                continue
            }
            guard tiles[i][j+size] == .tree else {
                continue
            }
            guard tiles[i+size][j+size] == .tree else {
                continue
            }
            count += 1
        }
        return count
    }

    struct Position: Hashable {
        let i: Int
        let j: Int
    }

    struct Square: Hashable {
        let vertices: Set<Position>
    }

    func manhattan(_ a: Position, _ b: Position) -> Int {
        abs(b.i - a.i) + abs(b.j - a.j)
    }

    func chebyshev(_ a: Position, _ b: Position) -> Int {
        max(abs(b.i - a.i), abs(b.j - a.j))
    }

    func euclidean(_ a: Position, _ b: Position) -> Double {
        sqrt(pow(Double(b.i - a.i), 2.0) + pow(Double(b.j - a.j), 2.0))
    }

    func findPairs(in x: [Position]) -> [(Position, Position)] {
        var pairs = [(Position, Position)]()
        for i in 0..<x.count {
            for j in (i+1)..<x.count {
                pairs.append((x[i], x[j]))
            }
        }
        return pairs
    }

    func part2() -> Any {
        // Find all tree positions.
        var treePositions = Set<Position>()
        for i in 0..<tiles.count {
            for j in 0..<tiles[0].count {
                if tiles[i][j] == .tree {
                    treePositions.insert(Position(i: i, j: j))
                }
            }
        }
        // Create distances dictionary.
        var distances = [Position: [Int: [Position]]]()
        for a in treePositions {
            distances[a] = [:]
            for b in treePositions {
                let distance = manhattan(a, b)
                var sameDistance = distances[a]![distance, default: []]
                sameDistance.append(b)
                distances[a]![distance] = sameDistance

            }
        }
        // Count squares.
        var squares = Set<Square>()
        for (treeIndex, tree) in treePositions.enumerated() {
            print("Tree \(treeIndex) of \(treePositions.count)")
            for size in 1..<tiles.count {
                guard let suitableVertices = distances[tree]![size] else {
                    continue
                }
                let suitablePairs = findPairs(in: suitableVertices)
                for pair in suitablePairs {
                    for finalTree in treePositions {
                        guard manhattan(finalTree, pair.0) == size else {
                            continue
                        }
                        guard manhattan(finalTree, pair.1) == size else {
                            continue
                        }
                        guard finalTree != tree else {
                            continue
                        }
                        // Test diagonal distance is the same.
                        let diagonalA = manhattan(pair.0, pair.1)
                        let diagonalB = manhattan(tree, finalTree)
                        guard diagonalA == diagonalB else {
                            continue
                        }
                        // Test diagonal distance is >= side distance.
                        guard diagonalA >= size else {
                            continue
                        }
                        guard diagonalB >= size else {
                            continue
                        }
                        // Save square
                        squares.insert(Square(vertices: [tree, pair.0, pair.1, finalTree]))
                        break
                    }
                }
            }
        }

        return squares.count
    }
}
