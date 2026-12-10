# Prolog Puzzle Arcade

Fill a Sudoku grid one square at a time or play Tic-Tac-Toe against the computer. Both games use the keyboard. A separate Sudoku solver can check a puzzle for you.

![From double-click to first move: open Play Games.bat, press Down and Enter for Tic-Tac-Toe, select X, and enter 5. Magenta brackets surround the computer’s O in the top-left square.](docs/images/first-move.gif)

**Try the move shown above.** Double-click `Play Games.bat`, press **↓** once to highlight **Play Tic-Tac-Toe**, then press **Enter**. Press **Enter** again to play as X. Type **5** and press **Enter** to take the center. The computer replies in the top-left square, marked `[O]`.

## Start on Windows

1. **Install [SWI-Prolog for Windows](https://www.swi-prolog.org/download/stable)** once. The default installation folder works with the launcher.
2. **[Download the games as a ZIP](https://github.com/StrayDaemon/minigame_solver/archive/refs/heads/main.zip)**. Right-click the downloaded ZIP, choose **Extract All**, then **Extract**.
3. Open the extracted `minigame_solver-main` folder and **double-click `Play Games.bat`**. If Windows hides file extensions, it appears as **Play Games**. A window opens with the game menu.

Next time, just double-click the same launcher. Use **↑** and **↓** to move the **>** pointer. Press **Enter** to open the highlighted option. The selection wraps at either end of the list. Each menu or move replaces the previous screen. After a game or solver result, press **Enter** to return to the menu.

<details>
<summary>Start on macOS or Linux</summary>

Install [SWI-Prolog](https://www.swi-prolog.org/download/stable) and extract the game ZIP. Open Terminal, type `cd` followed by a space, drag the folder containing `main.pl` into the window, and press **Enter**. Then run:

```sh
swipl -q -s main.pl
```

</details>

## What the colors and symbols mean

| Indicator | How to read it |
| --- | --- |
| Highlighted row with `>` | The current menu choice. Press **Enter** to open it. |
| Magenta brackets `[ ]` on a square | The most recent move. In Sudoku, `[+4]` is a newly placed 4 and `[ .]` is a newly erased square. In Tic-Tac-Toe, `[X]` or `[O]` marks the last move by either side. |
| Cyan mark or `+digit` | Your Tic-Tac-Toe mark or a Sudoku number you entered. For example, `+4` is your 4 and a plain `4` is a starting clue. |
| Yellow mark | The computer’s Tic-Tac-Toe mark. If you play O, the computer’s X is yellow. |
| `.` or a numbered square | A dot is an empty Sudoku cell. In Tic-Tac-Toe, a number is an open square you can choose. |
| Red `[!]` | Read the message and try a different entry. |
| Green `[OK]` | The round or solver run has finished. The text beside it gives the result. |

## Switch menus and make a move

Press **↓** twice to highlight **Sudoku Solver**, then **Enter** to open it. Press **↑** once to wrap to **Main menu**, then **Enter** to return. The demo then selects **Play Tic-Tac-Toe** and plays the center. Watch for the brackets around the computer’s reply.

![The pointer moves down to Sudoku Solver and wraps up to Main menu. After the player selects Tic-Tac-Toe and plays 5, the refreshed board shows [O] in square 1.](docs/images/switch-menus.gif)

## Play your first Sudoku

Select **Play Sudoku**, then **Warm-up**. Both are the first choice, so you can press **Enter** twice from the main menu. Just three squares are empty. Each row, column, and 3×3 box needs the digits 1 through 9 exactly once.

Look at row **1**. It is missing a **4**, and the dot is in column **3**. Type `1 3 4` and press **Enter**. The first number picks the row, the second picks the column, and the last fills the square.

| Your next move | What happens |
| --- | --- |
| `5 5 5` | You fill the center square with a 5. |
| `9 9 9` | You fill the bottom-right square. **You solved the Sudoku!** |

![The last-move brackets travel from the 4 in the top row to the 5 in the center, then to the 9 that completes the warm-up.](docs/images/play-sudoku.gif)

For a full game, choose **Classic puzzle** in the Play Sudoku menu. To erase a move, enter its row and column followed by `0`. For example, `1 3 0` clears your entry in row 1, column 3. Starting clues stay in place. If a digit makes the puzzle impossible to finish, the game lets you try again.

## Play Tic-Tac-Toe

Select **Play Tic-Tac-Toe** at the main menu. Highlight **Play as X** to go first or **Play as O** to go second, then press **Enter**. Type the number of any empty square and press **Enter**. The computer plays its reply, then it's your turn again. Get three marks across, down, or diagonally to win.

**Try this round as X.** Enter `5` to take the center. The computer takes the top-left corner. On your next turns, enter `3`, `4`, `9`, and `8`, one per turn. Your `4` blocks the computer's left column, and the last move earns a draw.

![A complete Tic-Tac-Toe round. X plays 5, 3, 4, 9, and 8. O replies with 1, 7, 6, and 2. The brackets follow the latest mark and finish on X in square 8 for a draw.](docs/images/play-tic-tac-toe.gif)

## Bring your own Sudoku

To **play** a puzzle from paper, choose **Play Sudoku**, then **Play your own puzzle**. To **see its answer**, choose **Sudoku Solver** from the main menu, then **Enter a puzzle**.

Enter the clues one row at a time, left to right. Use a dot or `0` for each blank. For example, `53..7....` means the row starts with 5 and 3, skips two squares, then has a 7. You can paste these nine lines at the first row prompt to try the classic puzzle:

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

The solver reports whether there is one answer, several, or none. If no answer fits, check the clues you entered.

## Leaving a game or fixing a startup problem

- **To leave a game**, type `q` and press **Enter**. This returns you to the main menu and ends the current round. At a menu, **Q** leaves immediately. Select **Quit** at the main menu to close the arcade.
- **If the launcher asks for SWI-Prolog**, install it in the default folder, then double-click the launcher again. For a custom installation, make sure the folder containing `swipl.exe` is on your Windows PATH.
- **If the launcher can't find the game**, extract the whole ZIP and open the launcher beside `main.pl`. Keep the files in the same folder.
