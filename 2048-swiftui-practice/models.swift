//
//  models.swift
//  2048-swiftui-practice
//
//  Created by Cass Staley on 12/10/26.
//

import Foundation
import Observation

struct Tile: Identifiable, Equatable {
    let id = UUID()
    var value: Int
    var row: Int
    var column: Int
}

enum Direction {
    case up, down, left, right
}

struct Board: Equatable {
    static let size = 4
    private(set) var tiles: [Tile] = []   // empty squares simply have no tile

    //returns points earned
    mutating func move(_ direction: Direction) -> Int {
        var points = 0
        var absorbed: Set<UUID> = []

        // A "line" is a row for left/right, or a column for up/down
        for line in 0..<Board.size {
            // The line's squares, starting at the edge we're moving toward
            let squares = (0..<Board.size).map { square(line: line, step: $0, toward: direction) }

            // Positions in `tiles` of the tiles on those squares, in the same order
            let indices = squares.compactMap { square in
                tiles.firstIndex { $0.row == square.row && $0.column == square.column }
            }

            var nextFree = 0
            var mergeTarget: Int?   // last tile placed, if it can still merge

            for i in indices {
                if let target = mergeTarget, tiles[target].value == tiles[i].value {
                    tiles[target].value *= 2
                    points += tiles[target].value
                    absorbed.insert(tiles[i].id)
                    mergeTarget = nil   // only one merge per tile per move
                } else {
                    tiles[i].row = squares[nextFree].row
                    tiles[i].column = squares[nextFree].column
                    mergeTarget = i
                    nextFree += 1
                }
            }
        }

        tiles.removeAll { absorbed.contains($0.id) }
        return points
    }
    
    //spawns a 2 90% of the time, and a 4 10% of the time
    mutating func spawnTile() {
        var empty: [(row: Int, column: Int)] = []
        for row in 0..<Board.size {
            for column in 0..<Board.size {
                if !tiles.contains(where: { $0.row == row && $0.column == column }) {
                    empty.append((row: row, column: column))
                }
            }
        }

        guard let spot = empty.randomElement() else { return }
        let value = Int.random(in: 0..<10) == 0 ? 4 : 2
        tiles.append(Tile(value: value, row: spot.row, column: spot.column))
    }
    
    var canMove: Bool {
        [Direction.up, .down, .left, .right].contains { direction in
            var copy = self
            _ = copy.move(direction)
            return copy != self
        }
    }
    
    private func square(line: Int, step: Int, toward direction: Direction) -> (row: Int, column: Int) {
        let last = Board.size - 1
        switch direction {
        case .left:  return (row: line, column: step)
        case .right: return (row: line, column: last - step)
        case .up:    return (row: step, column: line)
        case .down:  return (row: last - step, column: line)
        }
    }
}

@Observable
final class Game {
    enum Status {
        case playing, won, lost
    }

    private(set) var board = Board()
    private(set) var score = 0
    private(set) var status = Status.playing

    init() {
        restart()
    }
    
    func move(_ direction: Direction) {
        guard status == .playing else { return }

        var newBoard = board
        let points = newBoard.move(direction)
        guard newBoard != board else { return }   // nothing moved, so no new tile

        newBoard.spawnTile()
        board = newBoard
        score += points

        if board.tiles.contains(where: { $0.value >= 2048 }) {
            status = .won
        } else if !board.canMove {
            status = .lost
        }
    }

    func restart() {
        board = Board()
        board.spawnTile()
        board.spawnTile()
        score = 0
        status = .playing
    }
}
