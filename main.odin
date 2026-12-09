package chess

import rl "vendor:raylib"

when MODE == "dynasty" { TITLE :: "DYNASTY CHESS" } else when MODE == "copy" { TITLE :: "COPY CHESS" } else { TITLE :: "STANDARD CHESS" }
CELL :: 75
ACCENT :: rl.Color{255,183,77,255}

load_symbols :: proc() -> rl.Font {
	points: [12]rune
	for &p,i in points { p = '♔' + rune(i) }
	font_data :: #load("assets/fonts/DejaVuSans.ttf")
	return rl.LoadFontFromMemory(".ttf", raw_data(font_data), i32(len(font_data)), 64, &points[0], len(points))
}

draw_game :: proc(g: ^Game, font: rl.Font) {
	rl.ClearBackground({34,40,49,255})
	rl.DrawText(TITLE, 20, 10, 28, ACCENT)
	rl.DrawText(cstring(&g.message[0]), 20, 50, 16, rl.RAYWHITE)
	for row,r in g.board {
		for piece,c in row {
			x,y := i32(c*CELL), i32((r+1)*CELL)
			sq := Square{r,c}
			bg := rl.Color{240,217,181,255} if (r+c)%2 == 0 else rl.Color{181,136,99,255}
			rl.DrawRectangle(x,y,CELL,CELL,bg)
			if sq == g.selected {
				rl.DrawRectangle(x,y,CELL,CELL,{255,200,87,180})
			} else if g.selected.row >= 0 && can_move(g,g.selected,sq) {
				rl.DrawRectangle(x,y,CELL,CELL,{144,238,144,120})
			}
			if piece.kind == .Empty { continue }
			if piece.kind == .King { rl.DrawRectangle(x,y,CELL,CELL,{255,215,0,150}) }
			ink := rl.WHITE if piece.side == .White else rl.Color{30,30,30,255}
			if font.texture.id != 0 && font.texture.id != rl.GetFontDefault().texture.id {
				symbols := [Kind]rune{.Empty = ' ', .Pawn = '♙', .Knight = '♘', .Bishop = '♗', .Rook = '♖', .Queen = '♕', .King = '♔'}
				code := symbols[piece.kind]
				if piece.side == .Black { code += 6 }
				rl.DrawTextCodepoint(font,code,{f32(x+10),f32(y+5)},64,ink)
			} else {
				letters := [Kind]cstring{.Empty = "", .Pawn = "P", .Knight = "N", .Bishop = "B", .Rook = "R", .Queen = "Q", .King = "K"}
				rl.DrawText(letters[piece.kind],x+22,y+16,42,ink)
			}
		}
	}
	if g.winner != .None {
		rl.DrawRectangle(0,0,600,675,{0,0,0,180})
		title: cstring = "White Wins!" if g.winner == .White else "Black Wins!"
		rl.DrawText(title, (600-rl.MeasureText(title,32))/2, 297, 32, ACCENT)
		rl.DrawText("Press R to restart", (600-rl.MeasureText("Press R to restart",20))/2, 357, 20, rl.RAYWHITE)
	}
}

main :: proc() {
	rl.InitWindow(600,675,TITLE)
	defer rl.CloseWindow()
	font := load_symbols()
	defer if font.texture.id != 0 { rl.UnloadFont(font) }
	rl.SetTargetFPS(60)
	g := new_game()
	for !rl.WindowShouldClose() {
		if rl.IsKeyPressed(.R) { g = new_game() }
		if rl.IsMouseButtonPressed(.LEFT) {
			x,y := rl.GetMouseX(), rl.GetMouseY()
			if x >= 0 && x < 600 && y >= CELL && y < 675 {
				click(&g, {int(y)/CELL-1,int(x)/CELL})
			}
		}
		rl.BeginDrawing()
		draw_game(&g,font)
		rl.EndDrawing()
	}
}
