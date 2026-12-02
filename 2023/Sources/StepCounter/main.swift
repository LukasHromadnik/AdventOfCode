import Foundation
import Core

let input = """
...........
.....###.#.
.###.##..#.
..#.#...#..
....#.#....
.##..S####.
.##..#...#.
.......##..
.##.#.####.
.##..##.##.
...........
"""

let input2 = """
.................................
.....###.#......###.#......###.#.
.###.##..#..###.##..#..###.##..#.
..#.#...#....#.#...#....#.#...#..
....#.#........#.#........#.#....
.##...####..##..S####..##...####.
.##..#...#..##..#...#..##..#...#.
.......##.........##.........##..
.##.#.####..##.#.####..##.#.####.
.##..##.##..##..##.##..##..##.##.
.................................
"""

let input3 = """
.....
.#.#.
..S#.
..#..
.....    
"""

let input4 = """
.................................
.....###.#......###.#......###.#.
.###.##..#..###.##..#..###.##..#.
..#.#...#....#.#...#....#.#...#..
....#.#........#.#........#.#....
.##...####..##...####..##...####.
.##..#...#..##..#...#..##..#...#.
.......##.........##.........##..
.##.#.####..##.#.####..##.#.####.
.##..##.##..##..##.##..##..##.##.
.................................
.................................
.....###.#......###.#......###.#.
.###.##..#..###.##..#..###.##..#.
..#.#...#....#.#...#....#.#...#..
....#.#........#.#........#.#....
.##...####..##..S####..##...####.
.##..#...#..##..#...#..##..#...#.
.......##.........##.........##..
.##.#.####..##.#.####..##.#.####.
.##..##.##..##..##.##..##..##.##.
.................................
.................................
.....###.#......###.#......###.#.
.###.##..#..###.##..#..###.##..#.
..#.#...#....#.#...#....#.#...#..
....#.#........#.#........#.#....
.##...####..##...####..##...####.
.##..#...#..##..#...#..##..#...#.
.......##.........##.........##..
.##.#.####..##.#.####..##.#.####.
.##..##.##..##..##.##..##..##.##.
.................................
"""

let selectedInput = mainInput
let numberOfSteps = 26501365 // 26501365

enum Element: String, GridElement {
    case empty = "."
    case start = "S"
    case rock = "#"
}
struct GridTask {
    let gridPoint: Point
    let startPoints: [Point]
    let startValues: [Int]
}

let inputGrid = Grid<Element>(selectedInput)
let rocks = inputGrid.indexes.filter { inputGrid[$0] == .rock }
let startPoint = inputGrid.find(.start)!
let inputWidth = inputGrid.numberOfColumns
let inputHeight = inputGrid.numberOfRows

let startingGridTask = GridTask(
    gridPoint: Point(0, 0),
    startPoints: [startPoint],
    startValues: [0]
)
var openPoints = Set<Point>()
var openGrids = [startingGridTask]
var closedGrids: Set<Point> = []

func addTask(
    gridPoint: Point,
    startPoints: [Point],
    startValues: [Int]
) {
    if closedGrids.contains(gridPoint) { return }
    if startValues.min()! > numberOfSteps { return }
    if openPoints.contains(gridPoint) { return }

    openGrids.append(
        GridTask(
            gridPoint: gridPoint,
            startPoints: startPoints,
            startValues: startValues
        )
    )
    openPoints.insert(gridPoint)
}

var result = 0

struct CacheKey: Hashable {
    let points: [Point]
    let values: [Int]
}

struct CacheValue {
    let countEven: Int
    let countOdd: Int
    let maxSteps: Int
    let grid: Grid<Int>
}

var cache: [CacheKey: CacheValue] = [:]

func print(_ grid: Grid<Int>) {
    let max = grid.indexes.map { String(grid[$0]).count }.max()!
    for i in 0..<grid.numberOfRows {
        for j in 0..<grid.numberOfColumns {
            let value = grid[i][j]
            let stringValue = value == -1 ? "." : String(value)
            let paddedValue = stringValue.padding(toLength: max, withPad: " ", startingAt: 0)
            print(paddedValue, terminator: " ")
        }
        print()
    }
}

func computeGridValue(_ grid: Grid<Int>, offset: Int) -> (Int, Int) {
    var countEven = 0
    var countOdd = 0

    for i in 0..<inputHeight {
        for j in 0..<inputHeight {
            let value = grid[i][j]
            let adjustedValue = value >= 0 ? value + offset : -1
            if adjustedValue >= 0 && adjustedValue <= numberOfSteps {
                if adjustedValue % 2 == 0 {
                    countEven += 1
                } else {
                    countOdd += 1
                }
            }
        }
    }

    return (countEven, countOdd)
}

var i = 0
while !openGrids.isEmpty {
    if i % 10000 == 0 {
        print(openGrids.count)
    }
    i += 1
    let task = openGrids.removeFirst()
    openPoints.remove(task.gridPoint)

    if closedGrids.contains(task.gridPoint) { continue }

    let min = task.startValues.min()!
    let key = CacheKey(points: task.startPoints, values: task.startValues.map { $0 - min })

    var grid: Grid<Int>
    let offset: Int
    
    if let cachedGrid = cache[key]?.grid {
        grid = cachedGrid
        offset = min
    } else {
        grid = Grid<Int>(repeating: -1, numberOfRows: inputHeight, numberOfColumns: inputWidth)
        for i in 0..<task.startPoints.count {
            grid[task.startPoints[i]] = task.startValues[i]
        }
        computeGrid(&grid, startingPoints: task.startPoints, rocks: rocks)
        offset = 0
    }
//    print(task)
//    print(cache[key] != nil ? "hit": "miss")
//    print(grid)

//    let computedCount = computeGridValue(grid, offset: offset)

    let count: Int
    if let cached = cache[key], cached.maxSteps + offset <= numberOfSteps {
        let isOffsetEven = offset % 2 == 0
        if isOffsetEven {
            count = cached.countEven
        } else {
            count = cached.countOdd
        }
    } else {
        let computedCount = computeGridValue(grid, offset: offset)
        count = numberOfSteps % 2 == 0 ? computedCount.0 : computedCount.1
    }

    result += count

    closedGrids.insert(task.gridPoint)

    var topIndexes: [Point] = []
    var leftIndexes: [Point] = []
    var rightIndexes: [Point] = []
    var bottomIndexes: [Point] = []
    for i in 0..<inputHeight {
        for j in 0..<inputWidth {
            if i == 0 {
                topIndexes.append(Point(i, j))
            }
            if j == 0 {
                leftIndexes.append(Point(i, j))
            }
            if j == inputWidth - 1 {
                rightIndexes.append(Point(i, j))
            }
            if i == inputHeight - 1 {
                bottomIndexes.append(Point(i, j))
            }
        }
    }


    // Top
    addTask(
        gridPoint: task.gridPoint.up(),
        startPoints: topIndexes.map { Point(grid.numberOfRows - 1, $0.j) },
        startValues: topIndexes.map { grid[$0] + 1 + offset }
    )

    // Left
    addTask(
        gridPoint: task.gridPoint.left(),
        startPoints: leftIndexes.map { Point($0.i, grid.numberOfColumns - 1) },
        startValues: leftIndexes.map { grid[$0] + 1 + offset }
    )

    // Right
    addTask(
        gridPoint: task.gridPoint.right(),
        startPoints: rightIndexes.map { Point($0.i, 0) },
        startValues: rightIndexes.map { grid[$0] + 1 + offset }
    )

    // Bottom
    addTask(
        gridPoint: task.gridPoint.down(),
        startPoints: bottomIndexes.map { Point(0, $0.j) },
        startValues: bottomIndexes.map { grid[$0] + 1 + offset }
    )

    if cache[key] == nil {
        let gridValues = grid.indexes.map { grid[$0] }
        let gridMin = gridValues.filter { $0 >= 0 }.min()!
        let gridMax = gridValues.max()!
        grid.indexes.forEach { if grid[$0] >= 0 { grid[$0] -= gridMin } }
        let counts = computeGridValue(grid, offset: 0)
        cache[key] = CacheValue(
            countEven: counts.0,
            countOdd: counts.1,
            maxSteps: gridMax,
            grid: grid
        )
    }
}

print(result)
