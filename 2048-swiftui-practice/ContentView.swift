//
//  ContentView.swift
//  2048-swiftui-practice
//
//  Created by Cass Staley on 12/9/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Hello, world!")
        }
        .padding()
    }
}

#Preview {
    ContentView()
}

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

    // Coming next:
    // mutating func move(_ direction: Direction) -> Int   // points earned
    // mutating func spawnTile()
    // var canMove: Bool
}

@Observable
final class Game {
    enum Status {
        case playing, won, lost
    }

    private(set) var board = Board()
    private(set) var score = 0
    private(set) var status = Status.playing

    // Coming next: move(_:) and restart()
}
