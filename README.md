# Chess Variants

This repository contains implementations of some chess variants I came up with.
This code was ~95% written by AI, with some minor adjustments.

SDL2 is used for rendering, and the code is written in C++.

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

### Building

```sh
make mode=copy
```
