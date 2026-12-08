import Algorithms
import simd

public struct Day06: AdventDay {

    public let data: String

    let connections: [Int: Set<Int>]

    let positions: [Int: SIMD2<Double>]
    let velocities: [Int: SIMD2<Double>]

    public init(data: String) {
        self.data = data
        let lines = data.split(separator: "\n")
        var connections = [Int: Set<Int>]()
        for line in lines {
            let split = line.split(separator: "-")
            let a = Int(split[0])!
            for b in split[1].split(separator: ",") {
                connections[a, default: []].insert(Int(b)!)
                connections[Int(b)!, default: []].insert(a)
            }
        }
        self.connections = connections

        var positions = [Int: SIMD2<Double>]()
        var velocities = [Int: SIMD2<Double>]()
        for light in connections.keys {
            let x = Double.random(in: -100...100)
            let y = Double.random(in: -100...100)
            positions[light] = SIMD2(x, y)
            velocities[light] = SIMD2(0, 0)
        }
        self.positions = positions
        self.velocities = velocities
    }

    // Replace this with your solution for the first part of the day's challenge.
    func part1() -> Any {
        let edges = Set(connections.filter({ $0.value.count == 2 }).map(\.key))
        guard edges.count == 4 else {
            fatalError("Expected exactly 4 edges!")
        }
        var visited = edges
        var workingSet = edges
        var lastValue: Int?
        while !workingSet.isEmpty {
            var newWorkingSet = Set<Int>()
            for light in workingSet {
                for connection in connections[light]! {
                    guard !visited.contains(connection) else {
                        continue
                    }
                    visited.insert(connection)
                    newWorkingSet.insert(connection)
                    lastValue = connection
                }
            }
            workingSet = newWorkingSet
        }
        return lastValue!
    }

    func force(
        on lightA: Int,
        from lightB: Int,
        k: Double = 1.0,
        damping: Double = 1,
        positions: [Int: SIMD2<Double>],
        velocities: [Int: SIMD2<Double>]
    ) -> SIMD2<Double> {
        let a = positions[lightA]!
        let b = positions[lightB]!
        let x = b - a

        let relativeVelocity = velocities[lightB]! - velocities[lightA]!

        let distance = simd_length(x)
        let direction = simd_normalize(x)
        let radialVelocity = simd_dot(relativeVelocity, direction)

        return
         k * (distance - 1.0) * direction
            + damping * radialVelocity * direction
    }

    func unconnectedRepulsion(
        on lightA: Int,
        from lightB: Int,
        k: Double = 1.0,
        minDistance: Double = 1.0,
        positions: [Int: SIMD2<Double>]
    ) -> SIMD2<Double> {
        let a = positions[lightA]!
        let b = positions[lightB]!
        let x = b - a

        let distance = simd_length(x)
        guard distance < minDistance else {
            return .zero
        }

        let direction = x / distance

        return -k * (minDistance - distance) * direction
    }

    func globalDragForce(
        on light: Int,
        globalDampening: Double = 0.05,
        velocities: [Int: SIMD2<Double>]
    ) -> SIMD2<Double> {
        return -velocities[light]! * globalDampening
    }

    func allForces(
        positions: [Int: SIMD2<Double>],
        velocities: [Int: SIMD2<Double>]
    ) -> [Int: SIMD2<Double>] {
        var forces = [Int: SIMD2<Double>]()

        // Unconnected repulsion:
        for a in connections.keys {
            for b in connections.keys where a < b {
                let force = unconnectedRepulsion(
                    on: a,
                    from: b,
                    positions: positions
                )
                forces[a, default: .zero] += force
                forces[b, default: .zero] -= force
            }
        }

        // Connected springs:
        for a in connections.keys {
            for b in connections[a]! {
                let forceAB = force(
                    on: a,
                    from: b,
                    positions: positions,
                    velocities: velocities
                )
                forces[a, default: .zero] += forceAB
            }
            forces[a, default: .zero] += globalDragForce(
                on: a,
                velocities: velocities
            )
        }
        return forces
    }

    func rungeKutta4(
        positions: inout [Int: SIMD2<Double>],
        velocities: inout [Int: SIMD2<Double>],
        dt: Double = 0.01
    ) {
        let p0 = positions
        let v0 = velocities

        // k1
        let k1p = v0
        let k1v = allForces(positions: p0, velocities: v0)

        // k2
        var p2 = p0
        var v2 = v0

        for light in p0.keys {
            p2[light]! += k1p[light]! * (dt / 2)
            v2[light]! += k1v[light, default: .zero] * (dt / 2)
        }

        let k2p = v2
        let k2v = allForces(positions: p2, velocities: v2)

        // k3
        var p3 = p0
        var v3 = v0

        for light in p0.keys {
            p3[light]! += k2p[light]! * (dt / 2)
            v3[light]! += k2v[light, default: .zero] * (dt / 2)
        }

        let k3p = v3
        let k3v = allForces(positions: p3, velocities: v3)

        // k4
        var p4 = p0
        var v4 = v0

        for light in p0.keys {
            p4[light]! += k3p[light]! * dt
            v4[light]! += k3v[light, default: .zero] * dt
        }

        let k4p = v4
        let k4v = allForces(positions: p4, velocities: v4)

        // Result from k1/2/3/4
        for light in p0.keys {
            positions[light]! = p0[light]!
                + (k1p[light]! + 2 * k2p[light]! + 2 * k3p[light]! + k4p[light]!) * (dt / 6)

            velocities[light]! = v0[light]!
                + (k1v[light, default: .zero]
                    + 2 * k2v[light, default: .zero]
                    + 2 * k3v[light, default: .zero]
                    + k4v[light, default: .zero]) * (dt / 6)
        }
    }

    func fixFixedLights(
        positions: inout [Int: SIMD2<Double>],
        velocities: inout [Int: SIMD2<Double>]
    ) {
        positions[1] = SIMD2(47, 30)
        positions[2] = SIMD2(29, 59)
        positions[3] = SIMD2(56, 35)
        velocities[1] = .zero
        velocities[2] = .zero
        velocities[3] = .zero
        /*
        positions[1] = SIMD2(11, 20)
        positions[2] = SIMD2(10, 22)
        positions[3] = SIMD2(12, 20)
        velocities[1] = .zero
        velocities[2] = .zero
        velocities[3] = .zero
         */
    }

    func kineticEnergy(velocities: [SIMD2<Double>]) -> Double {
        var total: Double = 0
        for velocity in velocities {
            total += 0.5 * simd_length_squared(velocity)
        }
        return total
    }

    func potentialEnergy(k: Double = 1, positions: [Int: SIMD2<Double>]) -> Double {
        var total: Double = 0
        for a in connections.keys {
            for b in connections[a]! where a < b {
                let x = simd_length(positions[b]! - positions[a]!)
                total += 0.5 * k * pow((x - 1), 2)
            }
        }
        return total
    }

    func energy(positions: [Int: SIMD2<Double>], velocities: [Int: SIMD2<Double>]) -> Double {
        return kineticEnergy(velocities: Array(velocities.values)) + potentialEnergy(positions: positions)
    }

    // Not yet working.
    func part2() -> Any {
        var positions = self.positions
        var velocities = self.velocities

        for step in 0..<1_000_000 {
            if step % 10 == 0 {
                let energy = energy(positions: positions, velocities: velocities)
                print("Step \(step), energy: \(energy)")
                // print("  Light 7 @ \(positions[7]!)")
                print("  Light 2026 @ \(positions[2026]!)")
            }
            fixFixedLights(
                positions: &positions,
                velocities: &velocities
            )
            rungeKutta4(
                positions: &positions,
                velocities: &velocities,
                dt: step > 50 ? 0.5 : 0.05
            )
        }

        print(positions[2026]!)
        return 32000
    }
}
