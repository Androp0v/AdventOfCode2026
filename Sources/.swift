import Algorithms

public struct Day04: AdventDay {

    public let data: String

    enum Instruction: Character, CaseIterable {
        case r = "r"
        case o = "o"
        case y = "y"
        case g = "g"
        case b = "b"
        case v = "v"
        case unknown = "?"
    }

    let barcodes: [[Instruction]]

    public init(data: String) {
        self.data = data
        let rawBarcodes = data.split(separator: "\n")
        self.barcodes = rawBarcodes.map { rawBarcode in
            rawBarcode.map {
                Instruction(rawValue: $0)!
            }
        }
    }

    func repeatedBarcode(
        from repetitionUnit: some RandomAccessCollection<Instruction>,
        count: Int
    ) -> [Instruction] {
        let repetitionCount = count / repetitionUnit.count + 1
        var finalBarcode = [Instruction]()
        for _ in 0..<repetitionCount {
            finalBarcode += repetitionUnit
        }
        return Array(finalBarcode.prefix(count))
    }

    func possibleInstructions(
        from partialBarcode: [Instruction],
        cache: inout [[Instruction]: Set<[Instruction]>]
    ) -> Set<[Instruction]> {
        guard partialBarcode.contains(.unknown) else {
            return [partialBarcode]
        }
        if let cachedResult = cache[partialBarcode] {
            return cachedResult
        }
        var finalBarcodes = Set<[Instruction]>()
        for (index, instruction) in partialBarcode.enumerated() {
            if instruction == .unknown {
                if index == partialBarcode.indices.last {
                    for instruction in Instruction.allCases.filter({ $0 != .unknown }) {
                        let finalBarcode = Array(partialBarcode[..<index] + [instruction])
                        finalBarcodes.insert(finalBarcode)
                    }
                } else {
                    for instruction in Instruction.allCases.filter({ $0 != .unknown }) {
                        for possibleBarcode in possibleInstructions(
                            from: Array(partialBarcode[(index+1)...]),
                            cache: &cache
                        ) {
                            let finalBarcode = Array(partialBarcode[..<index] + [instruction] + possibleBarcode)
                            finalBarcodes.insert(finalBarcode)
                        }
                    }
                }
                break
            }
        }
        cache[partialBarcode] = finalBarcodes
        return finalBarcodes
    }

    func fuzzyMatch(
        _ barcodeA: [Instruction],
        _ barcodeB: [Instruction]
    ) -> Bool {
        for (a, b) in zip(barcodeA, barcodeB) {
            if a == .unknown || b == .unknown {
                continue
            }
            guard a == b else {
                return false
            }
        }
        return true
    }

    func fuzzyMatch(
        repeating repetitionUnit: [Instruction],
        barcode: [Instruction]
    ) -> Bool {
        var repetitionIndex = 0
        for index in 0..<barcode.count {
            if barcode[index] != .unknown && repetitionUnit[repetitionIndex] != .unknown {
                guard repetitionUnit[repetitionIndex] == barcode[index] else {
                    return false
                }
            }
            // Advance the repetition index wrapping back.
            repetitionIndex += 1
            if repetitionIndex >= repetitionUnit.count {
                repetitionIndex = 0
            }
        }
        return true
    }

    // Replace this with your solution for the first part of the day's challenge.
    func part1() -> Any {
        var total = 0
        for barcode in barcodes {
            total += findLowestInstructions(for: barcode)
        }
        return total
    }

    func findLowestInstructions(
        for barcode: [Instruction]
    ) -> Int {
        var cache = [[Instruction]: Set<[Instruction]>]()
        for size in 1..<barcode.count {
            print(size)
            let partialRepetitionUnit = Array(barcode[0..<size])
            guard fuzzyMatch(repeating: partialRepetitionUnit, barcode: barcode) else {
                continue
            }
            let repetitionUnits = possibleInstructions(
                from: partialRepetitionUnit,
                cache: &cache
            )
            for repetitionUnit in repetitionUnits {
                if fuzzyMatch(
                    repeating: repetitionUnit,
                    barcode: barcode
                ) {
                    return size
                }
            }
        }
        return barcode.count
    }

    // Replace this with your solution for the second part of the day's challenge.
    func part2() -> Any {
        let fullBarcode = Array(barcodes.joined())
        return findLowestInstructions(for: fullBarcode)
    }
}
