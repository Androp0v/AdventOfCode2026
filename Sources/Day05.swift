import Algorithms
import Darwin

public struct Day05: AdventDay {

    public let data: String

    let buttons: [Button]

    enum Button: Equatable {
        case append(Int)
        case mult(Int)
        case div(Int)
        case replace(Int, Int)
        case oct
        case bksp
    }

    struct Number: Hashable, Equatable {
        var digits: [Int]

        var value: Int {
            var result = 0
            for (index, digit) in digits.reversed().enumerated() {
                result += Int(pow(Double(10), Double(index))) * digit
            }
            return result
        }

        static let zero = Number(digits: [0])

        mutating func trimLeadingZeros() {
            var newDigits = [Int]()
            var reachedFirstNumber = false
            for digit in digits {
                if digit == 0 && !reachedFirstNumber {
                    continue
                }
                if digit != 0 || reachedFirstNumber {
                    reachedFirstNumber = true
                    newDigits.append(digit)
                }
            }
            self.digits = newDigits
        }
    }

    public init(data: String) {
        self.data = data
        let buttons: [Button] = data
            .split(separator: " ")
            .map { return String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .map { (rawButton: String) -> Button in
                if rawButton == "[oct]" {
                    return .oct
                } else if rawButton == "[bksp]" {
                    return .bksp
                } else if rawButton.starts(with: "[*") {
                    let number = rawButton
                        .replacingOccurrences(of: "[", with: "")
                        .replacingOccurrences(of: "]", with: "")
                        .replacingOccurrences(of: "*", with: "")
                    return .mult(Int(number)!)
                } else if rawButton.starts(with: "[/") {
                    let number = rawButton
                        .replacingOccurrences(of: "[", with: "")
                        .replacingOccurrences(of: "]", with: "")
                        .replacingOccurrences(of: "/", with: "")
                    return .div(Int(number)!)
                } else if rawButton.contains("->") {
                    let contents = Array(rawButton)
                    let a = Int("\(contents[1])")!
                    let b = Int("\(contents[4])")!
                    return .replace(a, b)
                } else {
                    let number = rawButton
                        .replacingOccurrences(of: "[", with: "")
                        .replacingOccurrences(of: "]", with: "")
                    return .append(Int(number)!)
                }
            }

        self.buttons = buttons
    }

    // MARK: - Utils

    func intToDigits(_ value: Int) -> [Int] {
        String(value).compactMap { Int(String($0)) }
    }

    func digitsToInt(_ digits: [Int]) -> Int {
        var result = 0
        for (index, digit) in digits.reversed().enumerated() {
            result += Int(pow(Double(10), Double(index))) * digit
        }
        return result
    }

    func product<Element>(
        _ elements: [Element],
        repeating count: Int
    ) -> [[Element]] {
        guard count >= 0 else { return [] }
        guard count > 0 else { return [[]] }

        return (0..<count).reduce([[]]) { result, _ in
            result.flatMap { prefix in
                elements.map { prefix + [$0] }
            }
        }
    }

    // MARK: - Button actions

    func append(value: Int, to number: Number) -> Number {
        var newDigits = number.digits
        newDigits.append(value)
        if newDigits.first == 0 {
            newDigits.removeFirst()
        }
        return Number(digits: newDigits)
    }

    func mult(_ number: Number, by value: Int) -> Number {
        let newValue = number.value * value
        let newDigits = intToDigits(newValue)
        return Number(digits: newDigits)
    }

    func div(_ number: Number, by value: Int) -> Number {
        let newValue = Int(Double(number.value) / Double(value))
        let newDigits = intToDigits(newValue)
        return Number(digits: newDigits)
    }

    func replace(_ value: Int, with newValue: Int, in number: Number) -> Number {
        var newDigits = [Int]()
        for digit in number.digits {
            if digit == value {
                newDigits.append(newValue)
            } else {
                newDigits.append(digit)
            }
        }
        return Number(digits: newDigits)
    }

    func octal(from number: Number) -> Number {
        let intValue = Int(String(number.value, radix: 8, uppercase: false))!
        return Number(digits: intToDigits(intValue))
    }

    func bksp(in number: Number) -> Number {
        if number.digits.count == 1 {
            return Number(digits: [0])
        } else {
            let newDigits = Array(number.digits.dropLast(1))
            return Number(digits: newDigits)
        }
    }

    // MARK: - Transform

    func apply(_ button: Button, to number: Number) -> Number {
        switch button {
        case .append(let a):
            append(value: a, to: number)
        case .mult(let a):
            mult(number, by: a)
        case .div(let a):
            div(number, by: a)
        case .replace(let a, let b):
            replace(a, with: b, in: number)
        case .oct:
            octal(from: number)
        case .bksp:
            bksp(in: number)
        }
    }

    func applySequence(_ buttons: [Button], to number: Number) -> Number {
        var currentNumber = number
        for button in buttons {
            currentNumber = apply(button, to: currentNumber)
        }
        return currentNumber
    }


    // Replace this with your solution for the first part of the day's challenge.
    func part1() -> Any {
        let allCombinations = product(buttons, repeating: 3)
        var found = Set<Int>()
        for combination in allCombinations {
            var currentNumber = Number(digits: [0])
            for button in combination {
                currentNumber = apply(button, to: currentNumber)
                if !found.contains(currentNumber.value) {
                    print("Found \(currentNumber.value)")
                }
                found.insert(currentNumber.value)
            }
        }
        return found.reduce(0, +)
    }

    // Replace this with your solution for the second part of the day's challenge.
    func part2() -> Any {
        var found = Set<Int>()
        var workingSet = Set<Number>()
        
        workingSet.insert(Number(digits: [0]))
        found.insert(0)

        var buttonPresses = 0

        while !workingSet.isEmpty {
            buttonPresses += 1
            var newWorkingSet = Set<Number>()
            for number in workingSet {
                for button in buttons {
                    var result = apply(button, to: number)
                    result.trimLeadingZeros()
                    guard result.digits.count < 5 else { continue }
                    guard !found.contains(result.value) else { continue }
                    found.insert(result.value)
                    newWorkingSet.insert(result)
                }
            }
            workingSet = newWorkingSet
        }

        return found.reduce(0, +)
    }
}
