import Foundation
import Core
import Collections

func computeGrid(
    _ grid: inout Grid<Int>,
    startingPoints: [Point],
    rocks: [Point]
) {
    struct HeapElement: Comparable {
        let point: Point
        let value: Int

        static func < (lhs: HeapElement, rhs: HeapElement) -> Bool {
            lhs.value < rhs.value
        }
    }

    var open = Heap<HeapElement>()
    startingPoints
        .map { HeapElement(point: $0, value: grid[$0]) }
        .forEach { open.insert($0) }

    while !open.isEmpty {
        let element = open.popMin()!

        element.point.neighbors4().forEach { neighbor in
            if !grid.contains(neighbor) { return }
            if rocks.contains(neighbor) { return }

            let neighborValue = grid[neighbor]

            if neighborValue == -1 {
                grid[neighbor] = element.value + 1
                open.insert(HeapElement(point: neighbor, value: element.value + 1))
            }
//            } else if neighborValue > element.value + 1 {
//                grid[neighbor] = element.value + 1
//                open.insert(neighbor)
//            }
        }
    }
}
