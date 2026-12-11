//
//  ContentView.swift
//  2048-swiftui-practice
//
//  Created by Cass Staley on 12/9/26.
//

import SwiftUI

struct ContentView: View {
    @State private var game = Game()

    var body: some View {
        VStack(spacing: 16) {
            Text("Score: \(game.score)")
                .font(.title.bold())

            Text(statusMessage)
                .font(.headline)

            BoardView(board: game.board)

            Button("Reset") {
                withAnimation { game.restart() }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())   // lets you swipe anywhere on the screen
        .gesture(swipe)
    }

    private var statusMessage: String {
        switch game.status {
        case .playing: " "   // a space keeps the layout from jumping
        case .won: "You won!"
        case .lost: "You lost!"
        }
    }

    private var swipe: some Gesture {
        DragGesture(minimumDistance: 20)
            .onEnded { drag in
                let x = drag.translation.width
                let y = drag.translation.height

                // Whichever axis moved farther decides the direction
                let direction: Direction
                if abs(x) > abs(y) {
                    direction = x > 0 ? .right : .left
                } else {
                    direction = y > 0 ? .down : .up
                }

                withAnimation(.easeInOut(duration: 0.12)) {
                    game.move(direction)
                }
            }
    }
}

struct BoardView: View {
    let board: Board
    private let spacing: CGFloat = 8

    var body: some View {
        GeometryReader { geometry in
            let gaps = spacing * CGFloat(Board.size + 1)
            let side = (geometry.size.width - gaps) / CGFloat(Board.size)

            ZStack(alignment: .topLeading) {
                // The empty squares
                ForEach(0..<Board.size * Board.size, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.25))
                        .frame(width: side, height: side)
                        .offset(x: origin(of: index % Board.size, side: side),
                                y: origin(of: index / Board.size, side: side))
                }

                // The tiles, drawn on top
                ForEach(board.tiles) { tile in
                    TileView(value: tile.value)
                        .frame(width: side, height: side)
                        .offset(x: origin(of: tile.column, side: side),
                                y: origin(of: tile.row, side: side))
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .background(Color.gray.opacity(0.25), in: RoundedRectangle(cornerRadius: 12))
    }

    /// Distance from the board's edge to a given row or column.
    private func origin(of index: Int, side: CGFloat) -> CGFloat {
        spacing + CGFloat(index) * (side + spacing)
    }
}

struct TileView: View {
    let value: Int

    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(color)
            .overlay {
                Text(String(value))   // String() avoids showing "2,048"
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .foregroundStyle(.white)
                    .padding(4)
            }
    }

    /// Shifts from teal to pink as the value doubles.
    private var color: Color {
        let step = Double(value.trailingZeroBitCount - 1)   // 2 is 0, 4 is 1, ... 2048 is 10
        return Color(hue: 0.45 + step * 0.05, saturation: 0.65, brightness: 0.65)
    }
}

#Preview {
    ContentView()
}
