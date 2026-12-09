package chess

import "core:fmt"

MODE :: #config(MODE, "classic")
#assert(MODE == "classic" || MODE == "dynasty" || MODE == "copy")

Kind :: enum { Empty, Pawn, Knight, Bishop, Rook, Queen, King }
Side :: enum { None, White, Black }
Piece :: struct { kind: Kind, side: Side }
Square :: struct { row, col: int }
Game :: struct {
	board: [8][8]Piece,
	turn, winner: Side,
	selected: Square,
	message: [128]u8,
}

new_game :: proc() -> Game {
	g := Game{turn = .White, selected = {-1, -1}}
	back := [8]Kind{.Rook, .Knight, .Bishop, .Queen, .King, .Bishop, .Knight, .Rook}
	for kind, col in back {
		g.board[0][col] = {kind, .Black}
		g.board[1][col] = {.Pawn, .Black}
		g.board[6][col] = {.Pawn, .White}
		g.board[7][col] = {kind, .White}
	}
	fmt.bprintf(g.message[:], "White to move")
	return g
}

can_move :: proc(g: ^Game, from, to: Square) -> bool {
	p := g.board[from.row][from.col]
	target := g.board[to.row][to.col]
	if from == to || p.side != g.turn || target.side == p.side { return false }
	dr, dc := to.row-from.row, to.col-from.col
	r, c := abs(dr), abs(dc)
	switch p.kind {
	case .Empty: return false
	case .Pawn:
		step := -1 if p.side == .White else 1
		start := 6 if p.side == .White else 1
		if c == 1 { return dr == step && target.kind != .Empty }
		if c != 0 || target.kind != .Empty { return false }
		return dr == step || (from.row == start && dr == 2*step && g.board[from.row+step][from.col].kind == .Empty)
	case .Knight: return r*c == 2
	case .King: return max(r,c) == 1
	case .Rook: if r*c != 0 { return false }
	case .Bishop: if r != c { return false }
	case .Queen: if r*c != 0 && r != c { return false }
	}
	steps := max(r,c)
	for i in 1..<steps {
		if g.board[from.row+i*(dr/steps)][from.col+i*(dc/steps)].kind != .Empty { return false }
	}
	return true
}

promote_successor :: proc(g: ^Game, side: Side) -> bool {
	order := [5]Kind{.Queen, .Rook, .Bishop, .Knight, .Pawn}
	for kind in order {
		for &row in g.board {
			for &piece in row {
				if piece == (Piece{kind, side}) {
					piece.kind = .King
					fmt.bprintf(g.message[:], "%v %v promoted to King! | %v to move", side, kind, side)
					return true
				}
			}
		}
	}
	return false
}

move :: proc(g: ^Game, from, to: Square) {
	p := g.board[from.row][from.col]
	captured := g.board[to.row][to.col]
	when MODE == "copy" {
		copyable :: bit_set[Kind]{.Knight, .Bishop, .Rook, .Queen}
		if p.kind != .King && captured.kind in copyable {
			p.kind = captured.kind
		}
	} else {
		if p.kind == .Pawn && (to.row == 0 || to.row == 7) { p.kind = .Queen }
	}
	g.message = {}
	g.board[to.row][to.col] = p
	g.board[from.row][from.col] = {}
	g.turn = .Black if p.side == .White else .White
	if captured.kind == .King {
		when MODE == "dynasty" {
			if promote_successor(g, captured.side) { return }
		}
		g.winner = p.side
		fmt.bprintf(g.message[:], "%v wins!", p.side)
		return
	}
	fmt.bprintf(g.message[:], "%v to move", g.turn)
}

click :: proc(g: ^Game, at: Square) {
	if g.winner != .None { return }
	if g.board[at.row][at.col].side == g.turn {
		g.selected = at
		return
	}
	if g.selected.row >= 0 && can_move(g, g.selected, at) {
		move(g, g.selected, at)
	}
	g.selected = {-1, -1}
}
