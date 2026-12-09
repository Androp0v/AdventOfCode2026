import Testing

@testable import AdventOfCode

// Make a copy of this file for every day to ensure the provided smoke tests
// pass.
struct Day09Tests {

    @Test func testA() async throws {
        let testInput = """
          ...#..
          ......
          F...F.
          L..7..
          ......
          ...#..
          """
        let testOutput = """
          F-7#F7
          L.....
          F..JF.
          L..7..
          F.....
          L-J#LJ
          """
        let challenge = Day09(data: testInput)
        var grid = challenge.grid
        challenge.evolveUntilDeduced(grid: &grid, debug: false)
        #expect(challenge.stringFromGrid(grid) == testOutput)
    }

    @Test func testB() async throws {
        let testInput = """
          ..........
          .|.F..|...
          ..|....-..
          ...L.F-..J
          L...#...-.
          .....-...|
          ..7#L..|..
          |.........
          ..||..-.-.
          ..........
          """
        let testOutput = """
          F7F-.....7
          |||F..|L..
          ..||FJL-..
          ...LJF-..J
          L..7#L..-7
          F..JF-.F7|
          |F7#L..|||
          |||F...JLJ
          ||||..---7
          LJLJL----J
          """
        let challenge = Day09(data: testInput)
        var grid = challenge.grid
        challenge.evolveUntilDeduced(grid: &grid, debug: false)
        #expect(challenge.stringFromGrid(grid) == testOutput)
    }

    @Test func testC() async throws {
        let testInput = """
          F7#
          |||
          |.|
          |LJ
          L##
          """
        let testOutput = """
          F7#
          |||
          |||
          |LJ
          L##
          """
        let challenge = Day09(data: testInput)
        var grid = challenge.grid
        challenge.evolveUntilDeduced(grid: &grid, debug: false)
        #expect(challenge.stringFromGrid(grid) == testOutput)
    }

    @Test func testD() async throws {
        let testInput = """
          ...
          .#.
          ...
          """
        let testOutput = """
          F-7
          |#|
          L-J
          """
        let challenge = Day09(data: testInput)
        var grid = challenge.grid
        challenge.evolveUntilDeduced(grid: &grid, debug: false)
        #expect(challenge.stringFromGrid(grid) == testOutput)
    }

    @Test func testE() async throws {
        let testInput = """
          ###
          ...
          ---
          """
        let testOutput = """
          ###
          ---
          ---
          """
        let challenge = Day09(data: testInput)
        var grid = challenge.grid
        challenge.evolveUntilDeduced(grid: &grid, debug: false)
        #expect(challenge.stringFromGrid(grid) == testOutput)
    }

    @Test func testF() async throws {
        let testInput = """
          #.|
          #.|
          #.|
          """
        let testOutput = """
          #||
          #||
          #||
          """
        let challenge = Day09(data: testInput)
        var grid = challenge.grid
        challenge.evolveUntilDeduced(grid: &grid, debug: false)
        #expect(challenge.stringFromGrid(grid) == testOutput)
    }
}
