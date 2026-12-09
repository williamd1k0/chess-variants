# Chess Variants

This repository contains implementations of some chess variants I came up with.
This code was ~95% written by AI, with some minor adjustments.

The game is written in Odin and uses `vendor:raylib`. Build and play locally with Odin and Make. Each executable embeds DejaVu Sans for its chess symbols.

```sh
make run # Classic
make run mode=dynasty
make run mode=copy
```

## Dynasty Chess

A chess variant where capturing the king promotes one of the opponent's pieces to king instead of ending the game. The first player to lose all their pieces loses.
This implementation includes a predefined line of succession for promotions.

### The line of succession is as follows:
1. Queen
2. Rook
3. Bishop
4. Knight
5. Pawn

### Building
```sh
make mode=dynasty
```

## Copy Chess

A chess variant inspired by Kirby games, where capturing a piece also copies its type to the capturing piece.

### Rules
- When a piece captures another piece, the capturing piece immediately changes its type to match the captured piece.
- Kings are immune to copying: a king cannot copy another piece, and no piece can copy a king.
- Pawns cannot be copied (they are like the Waddle Dee of chess). However, a pawn that captures another piece will copy that piece’s type.
- Any other piece (Queen, Rook, Bishop, Knight) can be copied and may copy any other piece except kings and pawns.
- Example: if a bishop captures a rook, that bishop becomes a rook immediately and will move as a rook on subsequent turns.

### Building

```sh
make mode=copy
```
