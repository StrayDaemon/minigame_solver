# Prolog Puzzle Arcade

Solve a 9×9 Sudoku or play Tic-Tac-Toe against a minimax opponent. Both games run in one terminal menu and use the libraries included with SWI-Prolog.

## Start the arcade

1. Install [SWI-Prolog](https://www.swi-prolog.org/download/stable). Open a terminal and run `swipl --version` to check that your shell can find it.
2. Clone this repository and enter its folder. If you already have the project, open a terminal in the folder containing `main.pl` and skip to step 3.

   ```sh
   git clone https://github.com/StrayDaemon/minigame_solver.git
   cd minigame_solver
   ```

3. Start the program.

   ```sh
   swipl -q -s main.pl
   ```

```text
== Main menu ==
1  Sudoku Solver
2  Tic-Tac-Toe AI
0  Quit
```

Type a menu number and press **Enter**. In either game, type `q` to return to the main menu. At the main menu, `0` or `q` exits.

## Sudoku Solver

Choose **1** from the main menu, then **1** again to solve the built-in example. The program prints the original clues and the completed grid.

To solve your own puzzle, select **2** from the Sudoku menu. Enter nine rows from top to bottom. Each row takes nine cells, using `1`–`9` for clues and `.` or `0` for blanks. Spaces between cells are optional. If you mistype a row's length or enter an invalid character, you can re-enter that row.

Try pasting these nine lines at the first row prompt:

```text
53..7....
6..195...
.98....6.
8...6...3
4..8.3..1
7...2...6
.6....28.
...419..5
....8..79
```

This puzzle has a unique solution. Its first row reads `5 3 4 | 6 7 8 | 9 1 2`. When several solutions fit the clues, the solver displays one and reports the ambiguity. If the clues admit no solution, it tells you so and returns to the Sudoku menu.

### How the solver works

The solver models each blank as a finite-domain variable ranging from 1 to 9. It applies `all_distinct/1` to each row, column, and 3×3 box. When constraints alone leave choices open, `labeling/2` tries a cell with the fewest remaining values. The solver checks for a second completion to determine whether the first is unique.

## Tic-Tac-Toe AI

Choose **2** from the main menu. Pick **X** to go first or **O** to let the AI open. Enter the number shown in an empty square. For example, `5` plays the center on an empty board.

```text
 1 | 2 | 3
---+---+---
 4 | 5 | 6
---+---+---
 7 | 8 | 9
```

Each move replaces a square's number with an X or O. Three matching marks across, down, or diagonally win. A full board without a winning line is a draw. The program announces the result and returns to the main menu for another game.

### How the AI chooses

The AI searches legal moves through the end of the game. Minimax scores each move assuming the opponent will play their best reply. The AI prefers the quickest forced win and caches scores for positions reached through different move orders. Perfect play by both sides produces a draw.

## Run the tests

From the project folder, run:

```sh
swipl -q -s tests.pl -g run_tests -t halt
```

The tests cover Sudoku input, unique and ambiguous puzzles, conflicting clues, and Tic-Tac-Toe tactics. They also explore every possible human reply against the AI playing each side.
